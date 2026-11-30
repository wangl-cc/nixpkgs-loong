{
  description = "Personal Nix packages maintained by wangl-cc";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      packagesFor = pkgs: {
        rgbctl = pkgs.callPackage ./pkgs/rgbctl/package.nix { };
      };
    in
    {
      packages.x86_64-linux = packagesFor nixpkgs.legacyPackages.x86_64-linux;
      overlays.default = final: _: packagesFor final;
      nixosModules.rgbctl = import ./pkgs/rgbctl/module.nix;
    };
}
