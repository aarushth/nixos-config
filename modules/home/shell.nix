{ pkgs, lib, ... }:
{
  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
    options = [ "--cmd cd" ];
  };
  programs.fzf.enable = true;
  # Load a project's flake devShell on cd (`use flake` in .envrc).
  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    nix-direnv.enable = true;
  };
  home.packages = with pkgs; [
    fastfetch
    lazygit
    unzip
    wl-clipboard
    claude-code
    gh
    awscli2
  ];

  xdg.mimeApps.defaultApplications."x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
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
        systemctl --user restart hyprpolkitagent
      } 

      function nixosswitch() {
        cd ~/nixos-config
        git add -A
        sudo nixos-rebuild switch --flake .#aarushlaptop
        systemctl --user restart hyprpolkitagent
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

      # A snowflake at the start of the prompt while a Nix dev shell is loaded
      # (direnv `use flake` or `nix develop` both set IN_NIX_SHELL).
      __nix_ps1() { [ -n "$IN_NIX_SHELL" ] && printf '❄ '; }

      PS1="''${BLUE} \$(__nix_ps1)\\u@\\h ''${SEP_BLUE_TO_PINK}''${PINK} \\w ''${SEP_PINK_TO_GREEN}''${GREEN} \[\e[0m\]\$ "

      export PS1
    '';
  };
}
