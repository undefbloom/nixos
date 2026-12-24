{ ... }: {
  flake.nixosModules.ghostty = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [ ghostty ];
  };

  flake.darwinModules.ghostty = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [ ghostty-bin ];
  };
}
