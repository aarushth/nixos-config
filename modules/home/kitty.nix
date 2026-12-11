{ ... }:
{
  programs.kitty = {
    enable = true;
    font = {
      name = "Hack Nerd Font";
      size = 11;
    };
    settings = {
      confirm_os_window_close = 0;
      enable_audio_bell = false;
      window_padding_width = 0;
      background_opacity = 0.7;
      foreground = "#4B09F5";
      background = "#000000";
      selection_foreground = "#000000";
      selection_background = "#02C939";
      remember_window_size = "no";

      allow_remote_control = "socket-only";
      listen_on = "unix:@kitty-{kitty_pid}";

    };
  };
  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "kitty.desktop" ];
  };
}
