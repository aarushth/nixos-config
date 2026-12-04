{ ... }:
{
  programs.biopass = {
    enable = true;
    services = [
      "login"
      "greetd"
    ];
  };
}
