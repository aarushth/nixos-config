{
  pkgs,
  inputs,
  ...
}:
{
  services.fprintd.enable = true;
  # KeePassXC (installed via home-manager) ships its Quick Unlock polkit action;
  # polkitd only reads actions from the system profile, so expose it there.
  # Its auth then goes through PAM "polkit-1", where biopass is enabled.
  environment.systemPackages = [ pkgs.keepassxc ];
  programs.biopass = {
    enable = true;
    package = (pkgs.callPackage "${inputs.biopass}/nix/package.nix" { }).overrideAttrs (old: rec {
      version = "2.0.0";
      src = pkgs.fetchurl {
        url = "https://github.com/phucvinh57/biopass/releases/download/${version}/biopass_${version}_amd64.deb";
        hash = "sha256-or1/HMD168WoMNLcBPnrDmYfwOSAdUlZGvaFC7U1I6E=";
      };
    });
    services = [
      "login"
      "polkit-1"
    ];
  };
  systemd = {
    tmpfiles.rules = [ "z /var/lib/biopass/users 0755 root root -" ];
    services."polkit-agent-helper@".serviceConfig = {
      PrivateDevices = false;
      DevicePolicy = "auto";
      DeviceAllow = [
        "char-video4linux rw"
        "char-media rw"
        "char-drm rw"
        "/dev/uinput rw"
      ];
    };
  };
}
