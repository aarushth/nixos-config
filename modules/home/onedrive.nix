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
    settings = {
      sync_dir = "${config.home.homeDirectory}/OneDrive";
      sync_root_files = "true";
    };
  };

  xdg.configFile."onedrive/sync_list".text = lib.concatLines [
    "/Documents"
    "/colleg"
    "/iatra"
  ];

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
      ExecStart = "${lib.getExe onedrive-tray} --silent-fail --onedrive-path ${lib.getExe config.programs.onedrive.package}";
      Restart = "on-failure";
      RestartSec = 7;
      # exit 1 = no tray found yet (bar still starting), so keep retrying
      RestartPreventExitStatus = 3;
      TimeoutStopSec = 90;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
