{ pkgs, config, ... }:
{
  home.packages = with pkgs; [
    wl-kbptr
  ];

  xdg.configFile."wl-kbptr".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/dotfiles/wl-kbptr";
}
