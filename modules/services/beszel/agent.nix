{
  flake.nixosModules.beszel-agent = {
    services.beszel.agent = {
      enable = true;
      environment.KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICs3/BbHKXHY9jn4rFTk36Zf8TBykMayryS7eDRWUkaR";
    };
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 45876 ];
  };
}
