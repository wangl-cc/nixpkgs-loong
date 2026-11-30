# Personal Nix packages

Nix packages for tools and forks maintained by wangl-cc.

## Run rgbctl

[rgbctl](https://github.com/wangl-cc/rgbctl) controls supported ENE DDR5 LEDs.
On `x86_64-linux`, this command prints help without accessing the hardware.

```sh
nix run github:wangl-cc/pkgs#rgbctl -- --help
```

## Use the overlay

Add the collection to your flake inputs.

```nix
inputs.personal-pkgs.url = "github:wangl-cc/pkgs";
inputs.personal-pkgs.inputs.nixpkgs.follows = "nixpkgs";
```

With `personal-pkgs` in scope from your flake outputs, add this NixOS module.

```nix
{ pkgs, ... }:
{
  nixpkgs.overlays = [ personal-pkgs.overlays.default ];
  environment.systemPackages = [ pkgs.rgbctl ];
}
```
