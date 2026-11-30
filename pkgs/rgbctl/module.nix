{
  config,
  lib,
  pkgs,
  ...
}:
let
  bootState = config.services.rgbctl.dram.bootState;
  rgbctl = pkgs.rgbctl or (pkgs.callPackage ./package.nix { });
in
{
  options.services.rgbctl.dram.bootState = lib.mkOption {
    type = lib.types.nullOr (
      lib.types.enum [
        "off"
        "rainbow"
      ]
    );
    default = null;
    example = "off";
    description = "DRAM lighting state to apply at boot. A null value leaves the lights untouched.";
  };

  config = lib.mkIf (bootState != null) {
    environment.systemPackages = [ rgbctl ];
    systemd.packages = [ rgbctl ];
    systemd.targets.multi-user.wants = [ "rgbctl@dram:${bootState}.service" ];
  };
}
