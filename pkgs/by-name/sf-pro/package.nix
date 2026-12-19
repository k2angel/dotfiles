{
  stdenvNoCC,
  fetchurl,
  installFonts,
  p7zip,
}:

stdenvNoCC.mkDerivation {
  pname = "sf-pro";
  version = "22.3d1e4";

  src = fetchurl {
    url = "https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg";
    hash = "sha256-W5FliCV8KIw7PISpE96NUmipbppqCYofjZFgQodGBcY=";
  };

  nativeBuildInputs = [
    installFonts
    p7zip
  ];

  unpackPhase = ''
    7z e $src
    7z e -tcpio Payload\~ "./Library/Fonts/*"
  '';
}
