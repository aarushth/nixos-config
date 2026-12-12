{
  config,
  pkgs,
  inputs,
  ...
}:
{
  xdg.configFile."hypr".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/dotfiles/hypr";

  home.packages = with pkgs; [
    grim
    slurp
    satty
    hyprshutdown
    hyprmoncfg
  ];

  services.awww = {
    enable = true;
    extraArgs = [ "--no-cache" ];
  };

  # hyprmoncfg's bundled unit is WantedBy=default.target, i.e. before Hyprland
  # is up, so tie it to the graphical session instead.
  systemd.user.services.hyprmoncfgd = {
    Unit = {
      Description = "Hyprland monitor profile daemon (hyprmoncfgd)";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.hyprmoncfg}/bin/hyprmoncfgd";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
  home.pointerCursor = {
    enable = true;
    package = pkgs.vanilla-dmz;
    name = "Vanilla-DMZ";
    size = 24;
    hyprcursor.enable = true;
  };
  services.hypridle.enable = true;
  services.hyprpolkitagent.enable = true;

  imports = [
    ./hyprexpo.nix
  ];
}
