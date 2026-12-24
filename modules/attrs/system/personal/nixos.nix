{ self, ... }: {
  flake.nixosModules.system-personal-nixos.imports = with self.nixosModules; [
    system-personal-shared
    bootloader-systemd
    networkmanager
    plasma
  ];
}
