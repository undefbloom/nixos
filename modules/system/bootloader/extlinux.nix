{ ... }: {
  flake.nixosModules.bootloader-extlinux = { pkgs, ... }: {
    boot.loader.grub.enable = false;
    boot.loader.generic-extlinux-compatible.enable = true;

    boot.kernelPackages = pkgs.linuxPackages_latest;
  };
}
