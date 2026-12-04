{ inputs, pkgs, ... }:
let
	hypr = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system};
in{
	programs.hyprland = {
		enable = true;
		package = hypr.hyprland;
		portalPackage = hypr.xdg-desktop-portal-hyprland;
	};
	hardware.graphics.enable = true;
	environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
