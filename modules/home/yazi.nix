{ config, pkgs, ... }:
{
  # Open folders (xdg-open, "Show in folder", onedrive tray, ...) in yazi
  # inside kitty instead of VSCodium.
  xdg.desktopEntries.yazi-kitty = {
    name = "Yazi";
    genericName = "File Manager";
    exec = "${config.programs.kitty.package}/bin/kitty ${config.programs.yazi.package}/bin/yazi %f";
    icon = "yazi";
    terminal = false;
    noDisplay = true; # launcher already has its own entry
    mimeType = [ "inode/directory" ];
  };
  xdg.mimeApps = {
    enable = true;
    defaultApplications."inode/directory" = "yazi-kitty.desktop";
  };

  # uses the yazi-wrapper.sh bundled with the package; only the terminal is customised
  xdg.configFile."xdg-desktop-portal-termfilechooser/config".text = ''
    [filechooser]
    default_dir = $HOME
    open_mode = suggested
    save_mode = last
    env = TERMCMD=kitty --class float -o background_opacity=1.0
  '';

  home.packages = with pkgs; [
    trash-cli
    mpv
  ];
  programs.yazi = {
    enable = true;
    enableBashIntegration = true;
    settings = {
      mgr = {
        sort_by = "natural";
        show_hidden = true;
      };
    };
    keymap = {
      mgr.prepend_keymap = [
        {
          on = [
            "g"
            "c"
          ];
          run = "cd ~/nixos-config";
          desc = "cd to my nix config";
        }
        {
          on = [ "R" ];
          run = "plugin recycle-bin";
          desc = "Open Recycle Bin menu";
        }
        {
          on = [ "M" ];
          run = "plugin mount";
        }
        {
          on = [ "X" ];
          run = "plugin chmod";
          desc = "Chmod on selected files";
        }
        {
          on = [ "Q" ];
          run = "quit";
          desc = "quit yazi; overrider Q to behave same as q";
        }
      ];
    };
    plugins = with pkgs.yaziPlugins; {

      chmod.package = chmod;
      mount.package = mount;
      recycle-bin = {
        package = recycle-bin;
        setup = true;
      };
    };
  };

}
