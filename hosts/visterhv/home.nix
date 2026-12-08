{ pkgs, ... }:

{
  imports = [
    ./serviecs.nix
    ./sway.nix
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

  home.packages = with pkgs; [
    mcomix
    opencode
    opencommit
    pipe-rename
    seeker
    slsk-batchdl
    tdl
    xnviewmp

    sf-pro
  ];

  fonts.fontconfig = {
    enable = true;

    defaultFonts = {
      sansSerif = [
        "SF Pro"
        "Hiragino Sans"
        "Noto Sans CJK JP"
      ];
      serif = [
        "Hiragino Mincho ProN"
        "Noto Serif CJK JP"
      ];
    };
  };
}
