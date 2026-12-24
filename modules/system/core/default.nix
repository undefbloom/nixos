{ self, ... }: {
  flake.nixosModules.core = { ... }: {
    imports = with self.nixosModules; [
      user
      locale
      nix
      ssh
      firewall
      sops
      rebuild
    ];

    system.stateVersion = "26.05";
  };

  flake.darwinModules.core = { ... }: {
    imports = with self.darwinModules; [
      user
      nix
      sops
      rebuild
    ];

    system.configurationRevision = self.rev or self.dirtyRev or null;
    system.stateVersion = 6;
  };
}
