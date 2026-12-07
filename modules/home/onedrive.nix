{
  config,
  lib,
  pkgs,
  ...
}:
let
  onedrive-tray = pkgs.callPackage ../../pkgs/onedrive-tray.nix { };
in
{
  programs.onedrive = {
    enable = true;
    # Ported from Fedora (~/.config/onedrive-onedrive/config, written by DriveDeck)
    settings = {
      sync_dir = "${config.home.homeDirectory}/OneDrive";
      sync_root_files = "true";
    };
  };

  # programs.onedrive.settings only covers `config`; sync_list goes next to it.
  # (Built from a list because '' strings don't strip tab indentation.)
  xdg.configFile."onedrive/sync_list".text = lib.concatLines [
    "/Documents"
    "/colleg"
    "/iatra"
  ];

  # Tray icon that runs `onedrive --verbose --monitor` itself and shows its
  # status, so it replaces a standalone onedrive sync service.
  # https://github.com/DanielBorgesOliveira/onedrive_tray
  systemd.user.services.onedrive-tray = {
    Unit = {
      Description = "OneDrive sync (tray icon)";
      After = [
        "graphical-session.target"
        "network-online.target"
      ];
      Wants = [ "network-online.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${lib.getExe onedrive-tray} --silent-fail --onedrive-path ${lib.getExe config.programs.onedrive.package}";      Restart = "on-failure";
      RestartSec = 7;
      # exit 1 = no tray found yet (bar still starting), so keep retrying
      RestartPreventExitStatus = 3;
      TimeoutStopSec = 90;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
