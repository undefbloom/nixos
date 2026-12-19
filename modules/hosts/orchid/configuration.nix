{ ... }: {
  flake.darwinModules.orchidConfiguration = { nixpkgs, ... }: {
    nixpkgs.hostPlatform = "aarch64-darwin";
  };
}
