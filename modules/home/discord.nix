{ pkgs, ... }:
{
  programs.nixcord = {
    enable = true;
    discord.enable = false;
    discord.silenceNoModClientWarning = true;
    vesktop.enable = true;
  };
}
