{ self, inputs, ... }: {
  flake.nixosConfigurations.greenhouse = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      greenhouseConfiguration
      system-server
      luks-swap
      luks-tpm
      intel-gpu
      caddy-internal
      jellyfin
      seerr
      minecraft-server
      factorio-server
      immich
      tranquil-pds
      tangled-knot
      tangled-spindle
      git-mirror
      tome
      radicale
      suwayomi
      beszel-hub
      beszel-agent
      pocket-id
    ];
  };
}
