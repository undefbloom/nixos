{ ... }: {
  flake.darwinModules.orchidConfiguration = { nixpkgs, ... }: {
    nixpkgs.hostPlatform = "aarch64-darwin";
    homebrew = {
      enable = true;
      enableZshIntegration = true;
    };

    my.user.name = "tim";

    networking.hostName = "orchid";
    networking.localHostName = "orchid";
    networking.computerName = "Orchid";
  };
}
