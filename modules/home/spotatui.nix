{
  inputs,
  pkgs,
  config,
  ...
}:
let
  spotatui = inputs.spotatui.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.aws-lc ];
    cargoBuildFeatures = (old.cargoBuildFeatures or [ ]) ++ [
      "soloist"
      "cover-art"
    ];
    doCheck = false;
  });
in
{
  home.packages = [
    spotatui
    pkgs.soloist
  ];

  # Link only config.yml (not the whole dir) so secrets like
  # soloist_credentials.yml and runtime state stay out of the repo.
  # Out-of-store so spotatui's Settings screen can still save changes.
  xdg.configFile."spotatui/config.yml".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/dotfiles/spotatui/config.yml";

}
