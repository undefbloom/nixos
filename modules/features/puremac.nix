{ ... }: {
  flake.darwinModules.puremac = { ... }: {
    homebrew.casks = [ "puremac" ];
  };
}
