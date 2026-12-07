{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Extra QML modules quickshell should be able to import.
  qmlModules = [
    (pkgs.callPackage ../../pkgs/qtquickdesigner-components.nix { }) # QtQuick.Studio.*
    pkgs.qt6.qt5compat # Qt5Compat.GraphicalEffects
  ];
  qmlPath = lib.makeSearchPath pkgs.qt6.qtbase.qtQmlPrefix qmlModules;

  # Wrap quickshell so its QML engine can find those modules.
  # No rebuild of quickshell needed.
  quickshell = pkgs.symlinkJoin {
    name = "quickshell-with-extra-qml";
    paths = [ pkgs.quickshell ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      			for bin in quickshell qs; do
      				wrapProgram $out/bin/$bin --prefix QML_IMPORT_PATH : ${qmlPath}
      			done
      		'';
    meta.mainProgram = "quickshell";
  };
in
{

  home.packages = with pkgs; [
    libnotify
    nerd-fonts.symbols-only
  ];
  programs.quickshell = {
    enable = true;
    package = quickshell;
    # Started by graphical-session.target (via hyprland-session.target).
    systemd.enable = true;
  };
  # Stop with the session on logout (the HM unit only sets After/WantedBy).
  systemd.user.services.quickshell.Unit.PartOf = [ "graphical-session.target" ];
  home.sessionVariables.QS_ICON_THEME = "AdwaitaLegacy";

  xdg.configFile."quickshell".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/dotfiles/quickshell";

  programs.cava = {
    enable = true;
    settings = {
      general = {
        framerate = 30;
        bars = 24;
        sleep_timer = 1;
      };
      output = {
        method = "raw";
        channels = "mono";
        mono_option = "average";
        data_format = "ascii";
        ascii_max_range = 8;
      };
      smoothing.noise_reduction = 30;
    };
  };
}
