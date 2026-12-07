{ ... }:
{
  # mDNS: lets phones/desktops discover soloist (spotatui's playback engine)
  # as a Spotify Connect device, and lets spotatui find Cast speakers.
  # soloist's Connect pairing endpoint uses a random TCP port with no flag to
  # fix it, so that is opened temporarily for the one-time pairing instead.
  networking.firewall.allowedUDPPorts = [ 5353 ];
}
