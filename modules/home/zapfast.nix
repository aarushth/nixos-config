{ pkgs, ... }:
let
  # rfd (the file-dialog crate) dlopens libdbus-1.so to talk to
  # xdg-desktop-portal; the upstream wrapper doesn't put it on
  # LD_LIBRARY_PATH, so "Send files" silently failed.
  zapfast = pkgs.symlinkJoin {
    name = "zapfast-wrapped";
    paths = [ pkgs.zapfast ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/zapfast \
        --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath [ pkgs.dbus ]}
    '';
  };
in
{
  home.packages = [ zapfast ];
}
