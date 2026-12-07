{
  config,
  lib,
  pkgs,
  username,
  ...
}:

let
  cfg = config.features.razer;
in
{
  options = {
    features.razer = {
      enable = lib.mkEnableOption "Enable openrazer and razer-cli";
    };
  };

  config = lib.mkIf cfg.enable {
    hardware.openrazer = {
      enable = true;
      users = [ username ];
    };

    environment.systemPackages = [ pkgs.razer-cli ];
  };
}
