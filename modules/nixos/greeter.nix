{ ... }:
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
}
