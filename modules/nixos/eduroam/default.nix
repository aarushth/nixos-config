{ pkgs, ... }:
let

  environment.systemPackages = with pkgs; [
    (pkgs.python314.withPackages (ps: [
      ps.dbus-python
    ]))
  ];

  # JoinNow (SecureW2) writes its certs here and points the NetworkManager
  # profile at them, but wpa_supplicant runs as its own user with
  # ProtectHome=yes, so it can never read them in place.
  joinnow = "/home/aarushth/.joinnow";
  dest = "/etc/eduroam";

  sync = pkgs.writeShellApplication {
    name = "eduroam-cert-sync";
    runtimeInputs = with pkgs; [
      coreutils
      networkmanager
    ];
    text = ''
      # JoinNow writes the .crt and .p12 back to back; let it finish.
      sleep 3

      # shellcheck disable=SC2012
      p12=$(ls -t ${joinnow}/tls-client-certs/*.p12 2>/dev/null | head -n1 || true)
      # shellcheck disable=SC2012
      ca=$(ls -t ${joinnow}/*.pem 2>/dev/null | head -n1 || true)
      if [ -z "$p12" ] || [ -z "$ca" ]; then
        echo "no JoinNow cert/CA found, nothing to do"
        exit 0
      fi

      install -m 0640 -o root -g wpa_supplicant "$ca" ${dest}/ca.pem
      install -m 0640 -o root -g wpa_supplicant "$p12" ${dest}/client.p12
      echo "copied $(basename "$p12") to ${dest}"

      # Repoint any Wi-Fi profile JoinNow aimed at ~/.joinnow, then bring it up.
      nmcli -t -f UUID,TYPE con show | while IFS=: read -r uuid type; do
        [ "$type" = 802-11-wireless ] || continue
        case "$(nmcli -g 802-1x.client-cert con show "$uuid")" in
          ${joinnow}/*)
            echo "repointing $uuid"
            nmcli con mod "$uuid" \
              802-1x.ca-cert ${dest}/ca.pem \
              802-1x.client-cert ${dest}/client.p12 \
              802-1x.private-key ${dest}/client.p12 \
              802-1x.domain-suffix-match radius.uw.edu
            nmcli --wait 30 con up "$uuid" || true
            ;;
        esac
      done
    '';
  };
in
{

  environment.systemPackages = with pkgs; [
    (pkgs.python314.withPackages (ps: [

      ps.dbus-python
    ]))
  ];
  systemd.tmpfiles.rules = [
    "d ${dest} 0750 root wpa_supplicant -"
  ];

  # Re-run the copy whenever JoinNow drops a new cert.
  systemd.paths.eduroam-cert-sync = {
    wantedBy = [ "multi-user.target" ];
    pathConfig.PathChanged = "${joinnow}/tls-client-certs";
  };

  systemd.services.eduroam-cert-sync = {
    description = "Copy JoinNow eduroam certs where wpa_supplicant can read them";
    after = [ "NetworkManager.service" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${sync}/bin/eduroam-cert-sync";
    };
  };
}
