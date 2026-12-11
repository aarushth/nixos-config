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

  xdg.configFile."xdg-desktop-portal-termfilechooser/config".text = ''
    [filechooser]
    default_dir = $HOME
    open_mode = suggested
    save_mode = last
    env = TERMCMD=kitty --class float -o background_opacity=1.0
  '';

  home.packages = with pkgs; [
    trash-cli
    meowpdf
  ];
  programs.mpv.enable = true;
  nixpkgs.overlays = [
    (final: prev: {
      mpv-unwrapped = prev.mpv-unwrapped.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ../../patches/mpv-kitty-alpha.patch ];
      });
    })
  ];
  programs.yazi = {
    enable = true;
    enableBashIntegration = true;
    initLua = ''
      require("zoxide"):setup { update_db = true }
    '';
    settings = {
      mgr = {
        sort_by = "natural";
        show_hidden = true;
      };
      opener = {
        play-kitty = [
          {
            run = "mpv --vo=kitty --vo-kitty-use-shm=yes --really-quiet %s";
            block = true;
            desc = "Play in kitty";
            for = "unix";
          }
        ];
        play-window = [
          {
            run = "mpv --force-window %s";
            orphan = true;
            desc = "Play in mpv window";
            for = "unix";
          }
        ];
        view-kitty = [
          {
            run = "mpv --vo=kitty --vo-kitty-use-shm=yes --image-display-duration=inf --autocreate-playlist=same --really-quiet %s";
            block = true;
            desc = "View folder in kitty";
            for = "unix";
          }
        ];
        pdf-kitty = [
          {
            run = "meowpdf %s";
            block = true;
            desc = "View pdf in kitty";
            for = "unix";
          }
        ];
      };
      open.prepend_rules = [
        {
          url = "*.patch";
          use = "edit";
        }
        {
          mime = "image/*";
          use = [ "view-kitty" ];
        }
        {
          mime = "application/pdf";
          use = [ "pdf-kitty" ];
        }
        {
          mime = "video/*";
          use = [
            "play-kitty"
            "play-window"
          ];
        }
      ];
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
