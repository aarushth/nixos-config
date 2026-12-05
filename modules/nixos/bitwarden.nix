{ pkgs, ... }:
{
  # Installed system-wide (not via home-manager) so polkit picks up
  # com.bitwarden.Bitwarden.policy, which biometric unlock needs.
  environment.systemPackages = [ pkgs.bitwarden-desktop ];

  # Bitwarden keeps its biometric unlock key in a Secret Service keyring;
  # without one it reports biometrics as unavailable.
  # oo7's PAM module is enabled on `login`, which greetd includes, so the
  # keyring unlocks with the greeter password.
  services.oo7.enable = true;
}
