{ pkgs, ... }:
let
  discord = pkgs.discord.override {
    unwrappedDiscord = pkgs.discord.unwrappedDiscord.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        info=$out/opt/Discord/resources/build_info.json
        ${pkgs.jq}/bin/jq --arg m "$out/opt/Discord/modules" \
          '. + {disableUpdater: true, localModulesRoot: $m}' "$info" > "$info.tmp"
        mv "$info.tmp" "$info"
      '';
    });
  };
in
{
  home.packages = [ discord ];
}
