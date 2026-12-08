{ config, pkgs, ... }:

{
  imports = [
    ../visterhv/home.nix
    ./fonts.nix
    ./nixgl.nix
    ./virtualization.nix
  ];

  systemd.user.packages = [
    config.services.mako.package
  ];

  home.packages = with pkgs; [
    nix-serve-ng
    razer-cli
    wireguard-tools
    yay
  ];
}
