{ ... }:
{
  programs.mpv.enable = true;
  nixpkgs.overlays = [
    (final: prev: {
      mpv-unwrapped = prev.mpv-unwrapped.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./mpv-kitty-alpha.patch ];
      });
    })
  ];
}
