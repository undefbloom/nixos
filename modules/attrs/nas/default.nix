{ self, ... }: {
  flake.nixosModules.nas.imports = with self.nixosModules; [
    core
    bootloader-extlinux
    zfs
    nfs-server
    cli
    tailscale
  ];
}
