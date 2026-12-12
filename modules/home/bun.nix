{ ... }:
{
  programs.bun = {
    enable = true;
    settings.install.minimumReleaseAge = 172800;
  };
}
