{ self, inputs, ... }: {
  flake.nixosConfigurations.moonflower = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      moonflowerConfiguration
      personal
      plasma
      steamdeck
    ];
  };
}
