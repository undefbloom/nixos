{ self, ... }: {
  flake.nixosModules.cli.imports = with self.nixosModules; [
    zsh
    nvim
    git
    hyfetch
    starship
  ];

  flake.darwinModules.cli.imports = with self.darwinModules; [
    zsh
    nvim
    git
    hyfetch
    starship
  ];
}
