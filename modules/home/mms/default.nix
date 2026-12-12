{ pkgs, ... }:

let
  mms = pkgs.callPackage ./mms.nix { };
in
{
  home.packages = [
    mms
  ];
}
