{ pkgs, inputs, ... }:
let
  hyprexpo = inputs.hyprexpo.packages.${pkgs.stdenv.hostPlatform.system}.hyprexpo;
in
{
  # Stable path that dotfiles/hypr/hyprexpo.lua loads with hl.plugin.load.
  xdg.dataFile."hypr/plugins/hyprexpo.so".source = "${hyprexpo}/lib/libhyprexpo.so";
}
