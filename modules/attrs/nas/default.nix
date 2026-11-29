{ self, ... }: {
  flake.nixosModules.nas.imports = with self.nixosModules; [
    core
    bootloader-extlinux
    cli
    tailscale
  ];
}
