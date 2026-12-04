{
  description = "Personal Nix packages and Hy-MT3 model weights maintained by wangl-cc";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      modelsFor = pkgs: import ./models { inherit (pkgs) lib fetchurl linkFarm; };
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      packagesFor = pkgs: {
        rgbctl = pkgs.callPackage ./pkgs/rgbctl/package.nix { };
      };
    in
    {
      packages.x86_64-linux = packagesFor nixpkgs.legacyPackages.x86_64-linux;
      models = nixpkgs.lib.genAttrs systems (system: modelsFor nixpkgs.legacyPackages.${system});
      overlays.default = final: _: packagesFor final // modelsFor final;
      nixosModules.rgbctl = import ./pkgs/rgbctl/module.nix;
    };
}
