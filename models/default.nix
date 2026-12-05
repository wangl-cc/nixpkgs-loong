{
  lib,
  fetchurl,
  linkFarm,
}:
let
  fetchFile =
    source: path: hash:
    fetchurl {
      name = builtins.replaceStrings [ "/" ] [ "-" ] path;
      inherit hash;
      url = "https://huggingface.co/${source.repo}/resolve/${source.rev}/${path}";
    };

  # Keep each GGUF as a file so it can be passed straight to llama-server -m.
  ggufFiles =
    source:
    lib.mapAttrs' (
      name: hash:
      let
        quant = lib.toLower (lib.last (lib.splitString "-" (lib.removeSuffix ".gguf" name)));
      in
      lib.nameValuePair quant (fetchFile source name hash)
    ) source.files;

  # Transformers/vLLM read the tokenizer, config, index and shards from one directory.
  checkpoint =
    source:
    linkFarm (lib.last (lib.splitString "/" source.repo) + "-" + builtins.substring 0 8 source.rev) (
      lib.mapAttrsToList (name: hash: {
        inherit name;
        path = fetchFile source name hash;
      }) source.files
    );

  family =
    manifest:
    lib.mapAttrs (
      _: size:
      lib.optionalAttrs (size ? gguf) {
        gguf = lib.foldl' (variants: source: variants // ggufFiles source) { } size.gguf;
      }
      // lib.optionalAttrs (size ? safetensors) {
        safetensors = lib.mapAttrs (_: checkpoint) size.safetensors;
      }
    ) (builtins.fromJSON (builtins.readFile manifest));

  manifestDir = ./manifest;
  manifests = lib.filterAttrs (name: type: type == "regular" && lib.hasSuffix ".json" name) (
    builtins.readDir manifestDir
  );
in
lib.mapAttrs' (
  name: _: lib.nameValuePair (lib.removeSuffix ".json" name) (family (manifestDir + "/${name}"))
) manifests
