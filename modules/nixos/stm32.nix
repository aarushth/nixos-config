{ pkgs, ... }:
{
  # udev rules so ST-Link v1/v2/v3 probes are accessible without root.
  services.udev.packages = [ pkgs.stlink ];

  # Serial monitor access to /dev/ttyACM* (ST-Link VCP) and USB-UART adapters.
  users.users.aarushth.extraGroups = [ "dialout" ];
}
