{ pkgs, ... }:
{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    substituters = [ "https://hyprland.cachix.org" ];
    trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
  };
  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "--delete-older-than 3d";
  };
  nix.optimise.automatic = true;
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    openssl
    brightnessctl
    bluetui
  ];

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.tlp = {
    enable = true;
    pd.enable = true;
  };
  services.upower.enable = true;
  services.udisks2.enable = true;
}
