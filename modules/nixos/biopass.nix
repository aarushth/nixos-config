{ ... }:
{
  services.fprintd.enable = true;
  programs.biopass = {
    enable = true;
    services = [
      "login"
      "polkit-1" # face/fingerprint in polkit prompts (e.g. Bitwarden unlock)
    ];
  };

  # Let polkit's auth helper open the camera for biopass (docs/Polkit.md).
  systemd.services."polkit-agent-helper@".serviceConfig = {
    PrivateDevices = false;
    # biopass 1.x reads config/faces from ~/.config and ~/.local/share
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
