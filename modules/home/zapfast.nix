{ pkgs, ... }:
{
  home.packages = with pkgs; [
    zapfast
  ];
}
