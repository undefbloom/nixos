{ lib, ... }: {
  flake.nixosModules.beszel-agent = { config, ... }: {
    services.beszel.agent = {
      enable = true;
      environment.KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICs3/BbHKXHY9jn4rFTk36Zf8TBykMayryS7eDRWUkaR";
    };

    systemd.services.beszel-agent = lib.mkIf config.boot.zfs.enabled {
      path = [ config.boot.zfs.package ];
      serviceConfig = {
        PrivateDevices = lib.mkForce false;
        DeviceAllow = [ "/dev/zfs rw" ];
      };
    };

    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 45876 ];
  };
}
