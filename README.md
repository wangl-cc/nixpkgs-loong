# nixpkgs-loong

Nix packages for tools and forks maintained by wangl-cc.

## Run rgbctl

[rgbctl](https://github.com/wangl-cc/rgbctl) controls supported ENE DDR5 LEDs.
On `x86_64-linux`, this command prints help without accessing the hardware.

```sh
nix run github:wangl-cc/nixpkgs-loong#rgbctl -- --help
```

## Use the overlay

Add the collection to your flake inputs.

```nix
inputs.loong-pkgs.url = "github:wangl-cc/nixpkgs-loong";
inputs.loong-pkgs.inputs.nixpkgs.follows = "nixpkgs";
```

With `loong-pkgs` in scope from your flake outputs, add this NixOS module.

```nix
{ pkgs, ... }:
{
  nixpkgs.overlays = [ loong-pkgs.overlays.default ];
  environment.systemPackages = [ pkgs.rgbctl ];
}
```

## Set DRAM lighting at boot

Import the module from the same flake input to use the packaged systemd service.

```nix
{
  imports = [ loong-pkgs.nixosModules.rgbctl ];
  services.rgbctl.dram.bootState = "off";
}
```

Choose `"off"` or `"rainbow"` to apply that state at boot on supported hardware.
The default (`null`) leaves the lights untouched.

## Model weights

The `models` output provides Tencent Hy-MT2 and Hy-MT3 for Linux (x86_64 and aarch64) and Apple silicon Macs. Select a family, size and format. A GGUF output is one file. A Safetensors output is a model directory with its weights, configuration and tokenizer.

```sh
nix build '.#models.aarch64-darwin.hy-mt2."1.8b".gguf.q8_0'
nix build '.#models.x86_64-linux.hy-mt3."7b".safetensors'
nix build '.#models.x86_64-linux.hy-mt3."7b".safetensors.fp8'
```

The overlay exposes the same families as `pkgs.hy-mt2` and `pkgs.hy-mt3`. Use `safetensors` for the checkpoint as published and `safetensors.fp8` for its FP8 variant. List available GGUF variants for a size with `nix eval --json '.#models.aarch64-darwin.hy-mt3."7b".gguf' --apply builtins.attrNames`.

Each `models/<family>/sources.json` pins the Hugging Face revision and SHA-256 hashes for the selected files. Change the manifest when adopting a new model, quantization, or upstream revision.
