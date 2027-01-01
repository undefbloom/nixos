{ self, inputs, ... }: {
  flake.nixosConfigurations.arbor = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      arborConfiguration
      system-server
      caddy-edge
      edge-forward
      tangled-edge
      gatus
      beszel-agent
      headscale
    ];
  };
}
