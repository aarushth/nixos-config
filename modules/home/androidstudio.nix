{ pkgs, ... }:
{
  home.packages = with pkgs; [
    android-studio
    android-tools
  ];

  home.file.".ideavimrc".text = ''
    set clipboard+=unnamedplus
  '';
}
