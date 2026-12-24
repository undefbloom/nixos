{ self, inputs, ... }: {
  flake.nixosConfigurations.greenhouse = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      greenhouseConfiguration
      system-server
      intel-gpu
      caddy-internal
      jellyfin
      seerr
      forgejo
      minecraft-server
      immich
      tranquil-pds
      tangled-server
      git-mirror
    ];
  };
}
