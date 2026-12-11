{ pkgs, config, ... }:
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
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };
}
