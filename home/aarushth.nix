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
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "xdgdesktopportal";
    style.name = "adwaita-dark";
  };
  home.sessionVariables = {
    GTK_THEME = "Adwaita:dark";
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_QUICK_CONTROLS_STYLE = "org.kde.desktop";
  };

  # Link handlers carried over from the old hand-written ~/.config/mimeapps.list.
  xdg.mimeApps.defaultApplications = {
    "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
    "x-scheme-handler/bitwarden" = "bitwarden.desktop";
  };
}
