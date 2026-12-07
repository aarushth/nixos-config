{ pkgs, ... }:
let
  # Zoom bundles its own Qt; the global Qt style/theme overrides from
  # home/aarushth.nix break its QML UI (only the tray icon appears, no window).
  zoom = pkgs.symlinkJoin {
    name = "zoom-us-wrapped";
    paths = [ pkgs.zoom-us ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      for bin in zoom zoom-us; do
        [ -e "$out/bin/$bin" ] || continue
        wrapProgram "$out/bin/$bin" \
          --unset QT_STYLE_OVERRIDE \
          --unset QT_QUICK_CONTROLS_STYLE \
          --unset QT_QPA_PLATFORMTHEME
      done
    '';
  };
in
{
  home.packages = [ zoom ];
}
