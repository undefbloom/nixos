{ self, inputs, ... }: {
  flake.nixosConfigurations.soil = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      soilConfiguration
      system-nas
      manga-to-tome
      beszel-agent
    ];
  };
}
