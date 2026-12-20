{ self, ... }: {
  flake.nixosModules.dev.imports = with self.nixosModules; [ direnv ];
  flake.darwinModules.dev.imports = with self.darwinModules; [ direnv ];
}
