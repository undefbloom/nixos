{ ... }: {
  flake.darwinModules.orchidConfiguration = { nixpkgs, ... }: {
    nixpkgs.hostPlatform = "aarch64-darwin";

    my.user.name = "tim";
  };
}
