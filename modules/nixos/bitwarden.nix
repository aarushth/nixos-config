{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.bitwarden-desktop ];
  services.oo7.enable = true;
}
