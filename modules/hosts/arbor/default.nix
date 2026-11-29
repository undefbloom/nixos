{ self, inputs, ... }: {
  flake.nixosConfigurations.arbor = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      arborConfiguration
      server
      caddy-portal
      portal-forward
    ];
  };
}
