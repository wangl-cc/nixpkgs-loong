{
  description = "Personal Nix packages and model weights maintained by wangl-cc";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      packageDirs = lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./pkgs);
      entryFiles =
        filename:
        lib.filterAttrs (_: path: builtins.pathExists path) (
          lib.mapAttrs (name: _: ./pkgs + "/${name}/${filename}") packageDirs
        );
      packageFiles = entryFiles "package.nix";
      callPackages = callPackage: lib.mapAttrs (_: path: callPackage path { }) packageFiles;
      packagesFor =
        pkgs:
        builtins.intersectAttrs packageFiles (
          lib.makeScope pkgs.newScope (self: callPackages self.callPackage)
        );
      forAllSystems = lib.genAttrs lib.systems.flakeExposed;
    in
    {
      overlays.default =
        final: prev:
        callPackages final.callPackage
        // {
          models =
            (prev.models or { })
            // import ./models {
              inherit (final) lib fetchurl linkFarm;
            };
        };

      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        lib.filterAttrs (_: lib.meta.availableOn pkgs.stdenv.hostPlatform) (packagesFor pkgs)
      );

      nixosModules = entryFiles "module.nix";

      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system}.extend self.overlays.default;
          modelNames = map (d: d.name) (lib.collect lib.isDerivation pkgs.models);
        in
        {
          models =
            assert modelNames != [ ];
            builtins.deepSeq modelNames pkgs.emptyFile;
        }
      );
    };
}
