{ self, inputs, ... }: {
  flake.darwinConfigurations.orchid = inputs.nix-darwin.lib.darwinSystem {
    modules = with self.darwinModules; [
      orchidConfiguration
      core
      fonts
      cli
      dev
      ghostty
      puremac
    ];
  };
}
