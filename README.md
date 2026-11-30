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
inputs.personal-pkgs.url = "github:wangl-cc/nixpkgs-loong";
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

## Set DRAM lighting at boot

Import the module from the same flake input to use the packaged systemd service.

```nix
{
  imports = [ personal-pkgs.nixosModules.rgbctl ];
  services.rgbctl.dram.bootState = "off";
}
```

Choose `"off"` or `"rainbow"` to apply that state at boot on supported hardware.
The default (`null`) leaves the lights untouched.
