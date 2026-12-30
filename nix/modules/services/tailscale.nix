{ ... }:

{
  # Private network between own devices. Log in once per machine:
  # `sudo tailscale up`.
  services.tailscale.enable = true;

  # Orca mobile pairing, reachable over the tailnet only (not LAN).
  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 6768 ];
}
