{ self, ... }: {
  flake.nixosModules.personal.imports = with self.nixosModules; [
    core
    bootloader-systemd
    networkmanager
    cli
  ];
}
