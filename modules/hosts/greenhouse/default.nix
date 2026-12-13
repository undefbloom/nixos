{ self, inputs, ... }: {
  flake.nixosConfigurations.greenhouse = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      greenhouseConfiguration
      server
      intel-gpu
      caddy-internal
      jellyfin
      seerr
      forgejo
      minecraft-server
      immich
      searxng
      llama-cpp
      open-webui
    ];
  };
}
