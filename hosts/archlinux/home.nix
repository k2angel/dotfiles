{
  config,
  lib,
  pkgs,
  isNixOS,
  ...
}:

{
  imports = [
    ./serviecs.nix
    ./sway.nix
  ]
  ++ lib.optionals (!isNixOS) [
    ./fonts.nix
    ./nixgl.nix
    ./virtualization.nix
  ];

  features = {
    vesktop.enable = true;

    beets = {
      enable = true;
      directory = "/mnt/pirate/Music/Library";
    };
  };

  programs = {
    firefox.profiles.default.settings."browser.display.use_document_fonts" = 0;

    retroarch = {
      enable = true;

      cores = {
        np2kai.enable = true;
      };
    };
  };

  systemd.user.packages = lib.mkIf (!isNixOS) [
    config.services.mako.package
  ];

  home.packages =
    with pkgs;
    [
      mcomix
      opencode
      opencommit
      pipe-rename
      seeker
      slsk-batchdl
      tdl
      xnviewmp
    ]
    ++ lib.optionals (!isNixOS) [
      nix-serve-ng
      razer-cli
      wireguard-tools
      yay
    ];
}
