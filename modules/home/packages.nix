{ pkgs, ... }:

{
  home.packages = with pkgs; [
    _7zip-zstd
    android-tools
    duf
    dust
    fastfetch
    fd
    jq
    unar
    ripgrep
    trash-cli
    tree
    wl-clipboard
    wmenu
    xh
  ];
}
