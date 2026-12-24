{ self, inputs, ... }: {
  flake.nixosConfigurations.arbor = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      arborConfiguration
      system-server
      caddy-portal
      portal-forward
      tangled-edge
    ];
  };
}
