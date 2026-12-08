{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.bitwarden-desktop ];
  services.oo7.enable = true;
  xdg.mime.defaultApplications."x-scheme-handler/bitwarden" = "bitwarden.desktop";
}
