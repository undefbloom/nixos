{ self, ... }: {
  flake.darwinModules.system-personal-darwin.imports = with self.darwinModules; [
    system-personal-shared
    puremac
  ];
}
