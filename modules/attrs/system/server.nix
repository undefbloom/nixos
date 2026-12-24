{ self, ... }: {
  flake.nixosModules.system-server.imports = with self.nixosModules; [
    core
    bootloader-systemd
    cli
    tailscale
    domain
    trusted-proxies
    backup
  ];
}
