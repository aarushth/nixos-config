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
    awww
    hyprshutdown
    hyprmoncfg

  ];
  home.pointerCursor = {
    enable = true;
    package = pkgs.vanilla-dmz;
    name = "Vanilla-DMZ";
    size = 24;
    hyprcursor.enable = true;
  };
  services.hypridle.enable = true;
  services.hyprpolkitagent.enable = true;
}
