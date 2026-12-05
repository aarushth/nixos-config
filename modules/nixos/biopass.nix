{ ... }:
{
  services.fprintd.enable = true;
  programs.biopass = {
    enable = true;
    services = [
      "login"
    ];
  };
}
