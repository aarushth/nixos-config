{
  pkgs,
  config,
  lib,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    displaylink
  ];
  boot.extraModulePackages = [ config.boot.kernelPackages.evdi ];
  boot.initrd.kernelModules = [ "evdi" ];
  services.xserver.videoDrivers = [ "displaylink" ];
  systemd.services.dlm.wantedBy = lib.mkForce [ ];
  services.udev.extraRules = ''
    ACTION=="remove", SUBSYSTEM=="usb", ENV{PRODUCT}=="17e9/*", RUN+="${pkgs.systemd}/bin/systemctl --no-block stop dlm.service"
  '';
}
