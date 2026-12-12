{ pkgs, ... }:
# Lenovo Essential Wireless Keyboard G2 (USB 1a81:1026): userspace Fn/media-key
# support.  The keyboard only sends media keys after the host sends it a vendor
# HID feature report, and Fn+Esc needs a daemon to answer.  See README.md.
let
  # Top-row mode used until Fn+Esc is pressed for the first time:
  #   fkeys = F1-F12 primary, media icons on the Fn layer
  #   media = media icons primary, F1-F12 on the Fn layer
  defaultMode = "fkeys";
  # How often the daemon re-sends the mode (a USB port reset clears it silently).
  reapplySeconds = 60;

  # Kept in mutable /etc: the daemon rewrites MODE= on Fn+Esc so it survives reboot.
  conf = "/etc/default/lenovo-keyboard-g2";

  py = name: script: pkgs.writeShellScriptBin name ''
    exec ${pkgs.python3}/bin/python3 -I ${script} "$@"
  '';
  fnlock = py "lenovo-keyboard-g2-fnlock" ./fn-lock.py;
  fnlockd = py "lenovo-keyboard-g2-fnlockd" ./fnlock-daemon.py;

  applyService = {
    serviceConfig = {
      Type = "oneshot";
      EnvironmentFile = conf;
      # '-' so a missing keyboard is not reported as a unit failure
      ExecStart = "-${fnlock}/bin/lenovo-keyboard-g2-fnlock \${MODE}";
    };
  };
in
{
  environment.systemPackages = [
    fnlock
    (py "lenovo-keyboard-g2-monitor" ./monitor-hid.py)
    (py "lenovo-keyboard-g2-keymap" ./show-keymap.py)
  ];

  # Create the config with defaults only if it doesn't exist yet.
  systemd.tmpfiles.rules = [
    "f ${conf} 0644 root root - MODE=${defaultMode}\\nREAPPLY_SECONDS=${toString reapplySeconds}\\n"
  ];

  # When the keyboard's vendor interface appears, start the daemon bound to that
  # hidraw node (it applies the mode on start); systemd stops it on unplug.
  services.udev.extraRules = ''
    ACTION=="add|change", SUBSYSTEM=="hidraw", ENV{ID_VENDOR_ID}=="1a81", ENV{ID_MODEL_ID}=="1026", \
      ENV{ID_USB_INTERFACE_NUM}=="01", TAG+="systemd", \
      ENV{SYSTEMD_WANTS}="lenovo-keyboard-g2-fnlockd@%k.service"
  '';

  # Vendor keys the kernel leaves as KEY_UNKNOWN.  Keycodes must be <= 247 to be
  # bindable via XKB: f20 -> XF86AudioMicMute, f14 -> XF86Launch5.
  services.udev.extraHwdb = ''
    evdev:input:b0003v1A81p1026*
     KEYBOARD_KEY_0cff11=f20
     KEYBOARD_KEY_0cff27=f14
  '';

  systemd.services.lenovo-keyboard-g2-fnlock-resume = applyService // {
    description = "Reapply Lenovo Essential Wireless Keyboard G2 top-row mode after resume";
    after = [ "suspend.target" "hibernate.target" "hybrid-sleep.target" ];
    wantedBy = [ "suspend.target" "hibernate.target" "hybrid-sleep.target" ];
  };

  # Instance = hidraw node name (e.g. hidraw3); only runs while it exists.
  systemd.services."lenovo-keyboard-g2-fnlockd@" = {
    description = "Lenovo Essential Wireless Keyboard G2 Fn+Esc handler (%i)";
    bindsTo = [ "dev-%i.device" ];
    after = [ "dev-%i.device" "systemd-tmpfiles-setup.service" ];
    environment.LENOVO_FNLOCK_BIN = "${fnlock}/bin/lenovo-keyboard-g2-fnlock";
    serviceConfig = {
      ExecStart = "${fnlockd}/bin/lenovo-keyboard-g2-fnlockd";
      Restart = "on-failure";
      RestartSec = 2;
    };
  };
}
