{ pkgs, lib, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos
  ];

  environment.systemPackages = with pkgs; [
    sbctl
  ];
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.extraEntries."fedora.conf" = ''
    		title Fedora
    		efi /EFI/fedora/shimx64.efi
    	'';

  boot.kernelPackages = pkgs.linuxPackages_latest;

  security.polkit.enable = true;
  security.polkit.enablePkexecWrapper = true;
  networking.hostName = "aarushlaptop";
  networking.networkmanager.enable = true;

  # eduroam EAP-TLS certs live here (copied from ~/.joinnow by hand; keys stay out of the Nix store).
  # wpa_supplicant's sandbox (ProtectHome) can't read /home, so the certs must be outside it.
  systemd.tmpfiles.rules = [
    "d /etc/eduroam 0750 root wpa_supplicant -"
  ];

  time.timeZone = "America/Los_Angeles";
  nixpkgs.config.allowUnfree = true;
  security.sudo.wheelNeedsPassword = false;
  i18n.defaultLocale = "en_US.UTF-8";

  users.users.aarushth = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "audio"
      "video"
      "uinput"
    ];
  };

  hardware.uinput.enable = true;

  system.stateVersion = "26.05";

}
