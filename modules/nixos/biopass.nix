{ ... }:
{
  services.fprintd.enable = true;
  programs.biopass = {
    enable = true;
    services = [
      "login"
      "polkit-1"
    ];
  };

  security.pam.services.login.rules.auth.biopass.args = [ "authtok" ];

  systemd.services."polkit-agent-helper@".serviceConfig = {
    PrivateDevices = false;
    ProtectHome = "read-only";
    DevicePolicy = "auto";
    DeviceAllow = [
      "char-video4linux rw"
      "char-media rw"
      "char-drm rw"
      "/dev/uinput rw"
    ];
  };
}
