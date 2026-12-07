{ pkgs, ... }:

let
  mms = pkgs.callPackage ../../pkgs/mms.nix { };
in
{
  home.packages = [
    mms
  ];
}
