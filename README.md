# nixpkgs-loong

Personal Nix packages and model weights maintained by wangl-cc.

## Run a package

Run any package directly:

```sh
nix run github:wangl-cc/nixpkgs-loong#<package>
```

## Binary cache

Prebuilt packages for `x86_64-linux` and `aarch64-darwin` are published to Cachix (`nixConfig` in `flake.nix` advertises these settings for `nix run`, or add them to your Nix configuration):

```nix
nix.settings = {
  extra-substituters = [ "https://nixpkgs-loong.cachix.org" ];
  extra-trusted-public-keys = [
    "nixpkgs-loong.cachix.org-1:MT9H5Ob3ofBfmztR+2JJ1V5kDYUmzsh0Bvhjoi+dvQo="
  ];
};
```

Cache hits require matching build inputs: consume `loong-pkgs.packages.<system>.<name>` without `inputs.nixpkgs.follows`, or keep your `nixpkgs` input aligned with this flake (`overlays.default` evaluates packages against your own `nixpkgs`).

## Use as a flake input

Add the flake to your inputs:

```nix
inputs.loong-pkgs.url = "github:wangl-cc/nixpkgs-loong";
inputs.loong-pkgs.inputs.nixpkgs.follows = "nixpkgs";
```

### Overlay

Enable the overlay in your NixOS or nix-darwin configuration to expose packages as `pkgs.<name>` and model weights under `pkgs.models.<family>`:

```nix
{
  nixpkgs.overlays = [ loong-pkgs.overlays.default ];
}
```

### NixOS modules

Import any exported module from `loong-pkgs.nixosModules.<name>`:

```nix
{
  imports = [ loong-pkgs.nixosModules.<name> ];
}
```
