{ self, ... }: {
  flake.nixosModules.cli.imports = with self.nixosModules; [
    zsh
    nvim
    git
    hyfetch
    starship
  ];
}
