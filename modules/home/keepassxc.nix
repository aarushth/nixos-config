{ config, pkgs, ... }:
let
  package = pkgs.keepassxc.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/gui/DatabaseOpenWidget.cpp \
        --replace-fail "m_blockQuickUnlock = true;" ""
    '';
  });
  database = "${config.home.homeDirectory}/OneDrive/imp/Passwords.kdbx";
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
        UpdateBinaryPath = false;
      };
      GUI = {
        MinimizeToTray = true;
        MinimizeOnClose = true;
        MinimizeOnStartup = true;
        ShowTrayIcon = true;
        TrayIconAppearance = "monochrome-dark";
      };
      Security = {
        LockDatabaseIdle = true;
        LockDatabaseIdleSeconds = 300;
      };
      FdoSecrets = {
        Enabled = true;
        ShowNotification = true;
        ConfirmAccessItem = false;
        UnlockBeforeSearch = true;
      };
      SSHAgent = {
        Enabled = true;
        AuthSockOverride = "/run/user/1000/ssh-agent";
      };
    };
  };

  systemd.user.services.keepassxc = {
    Unit = {
      Description = "KeePassXC password manager";
      After = [
        "graphical-session.target"
        "ssh-agent.service"
      ];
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
