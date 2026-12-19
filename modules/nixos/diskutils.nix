{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    kdePackages.partitionmanager
    gdu
    impression
  ];
}
