{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  loginAuth = config.security.pam.services.login.rules.auth;
  pamPermit = "${config.security.pam.package}/lib/security/pam_permit.so";
in
{
  services.fprintd.enable = true;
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
  security.pam.services.login.rules.auth = {
    biopass = {
      control = lib.mkForce "[success=1 default=ignore]";
      args = [ "authtok" ];
    };
    biopass-skip = {
      order = loginAuth.biopass.order + 1;
      control = "[default=2]";
      modulePath = pamPermit;
    };
    oo7-biopass = {
      order = loginAuth.biopass.order + 2;
      control = "optional";
      modulePath = loginAuth.oo7.modulePath;
    };
    biopass-done = {
      order = loginAuth.biopass.order + 3;
      control = "sufficient";
      modulePath = pamPermit;
    };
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
