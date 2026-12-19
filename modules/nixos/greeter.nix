{
  config,
  lib,
  pkgs,
  ...
}:
let
  hyprland = config.programs.hyprland.package;
  regreet = config.services.displayManager.regreet.package;

  # Minimal Hyprland config used only to host ReGreet (instead of cage).
  # When ReGreet exits after a successful login, Hyprland is told to exit so
  # greetd can start the user's session.
  greeterConfig = pkgs.writeText "greeter-hyprland.lua" ''
    hl.config({
      misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
      },
      ecosystem = {
        no_update_news = true,
        no_donation_nag = true,
      },
    })

    hl.on("hyprland.start", function()
      hl.exec_cmd("${lib.getExe regreet}; ${hyprland}/bin/hyprctl dispatch 'hl.dsp.exit()'")
    end)
  '';
in
{
  services.displayManager.regreet = {
    enable = true;
    settings = {
      background = {
        path = ../../dotfiles/quickshell/config/wallpapers/destroyer.png;
        fit = "Cover";
      };
      GTK.application_prefer_dark_theme = true;
    };
  };

  services.greetd.settings.default_session.command = lib.mkForce "${pkgs.dbus}/bin/dbus-run-session ${hyprland}/bin/start-hyprland -- --config ${greeterConfig}";
}
