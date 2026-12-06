{ inputs, pkgs, ... }:
let
	hypr = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system};
in{
	programs.hyprland = {
		enable = true;
		package = hypr.hyprland;
		portalPackage = hypr.xdg-desktop-portal-hyprland;
	};
	xdg.portal = {
		extraPortals = [ pkgs.xdg-desktop-portal-termfilechooser ];
		# writes /etc/xdg/xdg-desktop-portal/hyprland-portals.conf,
		# which overrides the one shipped by the hyprland package
		config.hyprland = {
			default = [ "hyprland" "gtk" ];
			"org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
		};
	};
	hardware.graphics.enable = true;
	environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
