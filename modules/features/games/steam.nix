{ ... }: {
  flake.nixosModules.steam = { ... }: { programs.steam.enable = true; };
  flake.darwinModules.steam = { ... }: { homebrew.casks = [ "steam" ]; };
}
