{ self, ... }: {
  flake.nixosModules.system-nas.imports = with self.nixosModules; [
    core
    bootloader-extlinux
    zfs
    nfs-server
    smb-server
    cli
    tailscale
    backup-server
  ];
}
