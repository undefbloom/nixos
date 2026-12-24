{ ... }: {
  flake.nixosModules.tangled-edge = { config, ... }: {
    services.openssh.ports = [ 2200 ];

    # Forward port 22 as port 2222 via tailscale to greenhouse
    systemd.sockets.knot-ssh = {
      wantedBy = [ "sockets.target" ];
      socketConfig.ListenStream = "22";
    };
    systemd.services.knot-ssh = {
      requires = [ "knot-ssh.socket" ];
      after = [ "knot-ssh.socket" ];
      serviceConfig.ExecStart = "${config.systemd.package}/lib/systemd/systemd-socket-proxyd greenhouse:2222";
    };

    networking.firewall.allowedTCPPorts = [ 22 ];
  };
}
