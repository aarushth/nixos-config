-------------------
---- AUTOSTART ----
-------------------
-- quickshell, awww-daemon and hyprmoncfgd are systemd user services (see
-- modules/home/{quickshell,hyprland}.nix) started by hyprland-session.target.
-- Push the full session environment to systemd/D-Bus first, in the same
-- command, so those services see WAYLAND_DISPLAY, PATH, QT_*, etc.

hl.on("hyprland.start", function()
	hl.exec_cmd(
		"dbus-update-activation-environment --systemd --all && systemctl --user start hyprland-session.target"
	)

	-- hl.exec_cmd("drivedeck --tray")
end)

hl.on("hyprland.shutdown", function()
	os.execute("systemctl --user stop hyprland-session.target && sleep 0.1")
end)
