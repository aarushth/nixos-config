{ pkgs, config, ... }:
{
  home.packages = with pkgs; [
    wl-kbptr
  ];

  xdg.configFile."wl-kbptr/config".source = (pkgs.formats.ini { }).generate "config" {
    general = {
      modes = "split,click";
      cancellation_status_code = 0;
      home_row_keys = "hslfjkl;iuo";
    };

    mode_split = {
      pointer_size = 20;
      pointer_color = "#e22d";
      bg_color = "#2226";
      area_bg_color = "#11111188";
      vertical_color = "#8888ffcc";
      horizontal_color = "#008800cc";
      history_border_color = "#3339";
    };
    mode_click = {
      button = "left";
    };
  };
}
