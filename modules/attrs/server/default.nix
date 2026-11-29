{ self, ... }: {
  flake.nixosModules.server.imports = with self.nixosModules; [
    core
    bootloader-systemd
    cli
    tailscale
    domain
  ];
}
