# nixpkgs-loong

Personal Nix packages and model weights maintained by wangl-cc.

## Run a package

Run any package directly:

```sh
nix run github:wangl-cc/nixpkgs-loong#<package>
```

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
