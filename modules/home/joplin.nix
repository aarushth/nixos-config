{ config, pkgs, ... }:
{
  home.packages = with pkgs; [
    joplin-cli
  ];

  xdg.configFile."joplin/keymap.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/dotfiles/joplin/keymap.json";
}
