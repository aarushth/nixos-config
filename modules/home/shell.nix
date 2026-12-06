{ pkgs, lib, ... }:
{
  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
    options = [ "--cmd cd" ];
  };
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
  programs.fzf.enable = true;
  home.packages = with pkgs; [
    fastfetch
    lazygit
    unzip
    wl-clipboard
    claude-code
    trash-cli
  ];
  programs.bash = {
    enable = true;
    initExtra = lib.mkAfter ''
      if [[ -n $LAUNCH_YAZI ]]; then
          unset LAUNCH_YAZI
          y
      fi

    '';
    bashrcExtra = ''

      function homeswitch() {
        cd ~/nixos-config
        git add -A
        home-manager switch --flake .#aarushth@aarushlaptop
      } 

      function nixosswitch() {
        cd ~/nixos-config
        git add -A
        sudo nixos-rebuild switch --flake .#aarushlaptop
      } 
      claude() {
        local rc
        if [ -n "$KITTY_LISTEN_ON" ]; then
          kitten @ set-window-title Claude 2>/dev/null
        else
          printf '\033]0;Claude\007'
        fi
        command claude "$@"
        rc=$?
        [ -n "$KITTY_LISTEN_ON" ] && kitten @ set-window-title 2>/dev/null
        return $rc
      }


      C1="#4B09F5"
      C2="#02C939"

      hex_to_rgb() {
          local hex=''${1#"#"}
          printf "%d %d %d" 0x''${hex:0:2} 0x''${hex:2:2} 0x''${hex:4:2}
      }

      read r1 g1 b1 <<< "$(hex_to_rgb "$C1")"
      read r2 g2 b2 <<< "$(hex_to_rgb "$C2")"

      BLUE="\[\e[48;2;''${r1};''${g1};''${b1};38;2;255;255;255m\]"
      PINK="\[\e[48;2;''${r2};''${g2};''${b2};38;2;255;255;255m\]"

      SEP_BLUE_TO_PINK="\[\e[38;2;''${r1};''${g1};''${b1};48;2;''${r2};''${g2};''${b2}m\]"
      SEP_PINK_TO_GREEN="\[\e[38;2;''${r2};''${g2};''${b2};49m\]"

      PS1="''${BLUE} \\u@\\h ''${SEP_BLUE_TO_PINK}''${PINK} \\w ''${SEP_PINK_TO_GREEN}''${GREEN} \[\e[0m\]\$ "

      export PS1
    '';
  };
}
