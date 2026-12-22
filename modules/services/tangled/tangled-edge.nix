{ ... }: {
  flake.nixosModules.tangled-edge = { ... }: {
    services.openssh.ports = [
      22
      2200
    ];

    networking.firewall.allowedTCPPorts = [
      22
      2200
    ];
  };
}
