{ config, pkgs, ... }:
let
  # Upstream skips Quick Unlock enrollment when the password comes from outside
  # the unlock dialog (--pw-stdin / D-Bus). Drop that so the TPM auto-unlock at
  # login also arms fingerprint/face for later re-unlocks.
  package = pkgs.keepassxc.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/gui/DatabaseOpenWidget.cpp \
        --replace-fail "m_blockQuickUnlock = true;" ""
    '';
  });
  database = "${config.home.homeDirectory}/OneDrive/imp/Passwords.kdbx";
  # Master password sealed to this machine's TPM + host key, bound to this user
  # (systemd-creds host+tpm2). Login already required biopass/password, so this
  # replaces the old "biopass -> TPM -> pam_oo7" unlock chain. Create/refresh with:
  #   read -rsp 'Master password: ' pw; echo; mkdir -p ~/.local/state/keepassxc
  #   printf %s "$pw" | systemd-creds --user encrypt --with-key=host+tpm2 \
  #     --name=keepassxc-master - ~/.local/state/keepassxc/master.cred; unset pw
  masterCred = "${config.xdg.stateHome}/keepassxc/master.cred";
  launcher = pkgs.writeShellScript "keepassxc-tpm-unlock" ''
    if [ -r ${masterCred} ] && [ -r ${database} ] \
      && pw=$(${pkgs.systemd}/bin/systemd-creds --user decrypt \
                --name=keepassxc-master ${masterCred} -); then
      exec ${package}/bin/keepassxc --pw-stdin ${database} < <(printf '%s' "$pw")
    fi
    # No credential, or the TPM refused it (e.g. Secure Boot/firmware changed):
    # start normally and ask for the password.
    exec ${package}/bin/keepassxc
  '';
in
{
  programs.keepassxc = {
    enable = true;
    inherit package;
    settings = {
      General = {
        MinimizeAfterUnlock = true;
        ConfigVersion = 2;
      };
      Browser = {
        Enabled = true;
        # home-manager installs the native messaging manifest itself; stop
        # KeePassXC from trying to rewrite it (it would fail on the store path).
        UpdateBinaryPath = false;
      };
      GUI = {
        MinimizeToTray = true;
        # Closing the window (Hyprland killactive / the X button) hides it to
        # the tray instead of quitting. Quit from the tray menu to really exit.
        MinimizeOnClose = true;
        MinimizeOnStartup = true;
        ShowTrayIcon = true;
        TrayIconAppearance = "monochrome-dark";
      };
      # Lock after 1 min without interaction with KeePassXC. Locking also
      # removes SSH keys from the agent; re-unlock with fingerprint/face.
      Security = {
        LockDatabaseIdle = true;
        LockDatabaseIdleSeconds = 60;
      };
      # Secret Service (org.freedesktop.secrets), replacing oo7. Pick which
      # group is exposed in Settings > Database > Secret Service Integration.
      FdoSecrets = {
        Enabled = true;
        ShowNotification = true;
        ConfirmAccessItem = false;
        UnlockBeforeSearch = true;
      };
      # KeePassXC adds keys stored in the database to ssh-agent on unlock and
      # removes them on lock (configured per entry, in the SSH Agent tab).
      SSHAgent = {
        Enabled = true;
        AuthSockOverride = "/run/user/1000/ssh-agent";
      };
    };
  };

  # XDG autostart isn't wired into the Hyprland session, so start KeePassXC
  # as a user service: it must be running for secrets and SSH keys to work.
  systemd.user.services.keepassxc = {
    Unit = {
      Description = "KeePassXC password manager";
      After = [ "graphical-session.target" "ssh-agent.service" ];
      Wants = [ "ssh-agent.service" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${launcher}";
      Environment = [ "SSH_AUTH_SOCK=%t/ssh-agent" ];
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
