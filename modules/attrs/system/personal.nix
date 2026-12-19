{ self, ... }: {
  flake.nixosModules.system-personal.imports = with self.nixosModules; [
    core
    bootloader-systemd
    networkmanager
    cli
  ];
}
