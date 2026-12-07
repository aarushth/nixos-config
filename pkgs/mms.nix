{
  lib,
  stdenv,
  fetchFromGitHub,
  qt6,
  makeDesktopItem,
  copyDesktopItems,
}:
# Built from source (rather than the upstream AppImage) so it links against
# nixpkgs' Qt and picks up the system Qt theme / dark mode and native Wayland.
stdenv.mkDerivation (finalAttrs: {
  pname = "mms";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "mackorone";
    repo = "mms";
    rev = "v${finalAttrs.version}";
    hash = "sha256-0BfDA9sclKj43kbZKymDNpTBW9+L1H3ssuPWfWQMoIg=";
  };

  sourceRoot = "${finalAttrs.src.name}/src";

  # mms.pro writes build output to ../build and ../bin, outside sourceRoot.
  postUnpack = ''
    chmod u+w "$sourceRoot/.."
  '';

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
    copyDesktopItems
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtwayland
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 ../bin/mms $out/bin/mms
    install -Dm444 resources/icons/rabbit.png $out/share/icons/hicolor/64x64/apps/mms.png
    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "mms";
      desktopName = "mms";
      comment = "Micromouse simulator";
      exec = "mms";
      icon = "mms";
      categories = [ "Development" "Education" ];
    })
  ];

  meta = {
    homepage = "https://github.com/mackorone/mms";
    description = "A Micromouse simulator: write and test maze-solving code without a physical robot";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "mms";
  };
})
