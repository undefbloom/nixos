{ self, inputs, ... }: {
  flake.nixosConfigurations.moonflower = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      moonflowerConfiguration
      system-personal-nixos
      gui-comms
      steamdeck
    ];
  };
}
