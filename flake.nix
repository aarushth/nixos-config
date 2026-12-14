{
  description = "A simple NixOS flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprland.url = "github:hyprwm/Hyprland";
    hyprexpo = {
      url = "github:aarushth/hyprexpo";
      inputs.hyprland.follows = "hyprland";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote"; # pin to the latest release tag from the README
      inputs.nixpkgs.follows = "nixpkgs";
    };
    biopass = {
      url = "github:phucvinh57/biopass";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spotatui = {
      url = "github:LargeModGames/spotatui";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixcord = {
      url = "github:4evy/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    {
      nixosConfigurations = {
        aarushlaptop = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/aarushlaptop
            inputs.lanzaboote.nixosModules.lanzaboote
            inputs.biopass.nixosModules.default
          ];
        };
      };

      homeConfigurations = {
        "aarushth@aarushlaptop" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = { inherit inputs; };
          modules = [
            ./home/aarushth.nix
            inputs.nixcord.homeModules.nixcord
          ];
        };
      };
    };
}
