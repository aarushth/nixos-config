{ pkgs, ... }:
{
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
    gc = {
      automatic = true;
      dates = "daily";
      options = "--delete-older-than 3d";
    };
    optimise.automatic = true;
  };
  nixpkgs.config.allowUnfree = true;

  # Run prebuilt, dynamically linked binaries that npm/bun packages download
  # (Prisma engines, oxlint, workerd, ...) without patching them.
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      openssl
      stdenv.cc.cc.lib
      zlib
    ];
  };

  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    openssl
    brightnessctl
  ];

}
