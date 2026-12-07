{ pkgs, ... }:
{
  imports = [ ../modules/home ];

  home = {
    username = "aarushth";
    homeDirectory = "/home/aarushth";
  };

  programs.home-manager.enable = true;
  systemd.user.startServices = "sd-switch";
  nixpkgs.config.allowUnfree = true;

  home.stateVersion = "26.05";
  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
  };
  # Optional: explicit GTK dark theme fallback for older/non-portal apps
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
  };

}
