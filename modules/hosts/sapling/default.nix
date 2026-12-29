{ self, inputs, ... }: {
  flake.nixosConfigurations.sapling = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      saplingConfiguration
      system-personal-nixos
      hyprland
    ];
  };
}
