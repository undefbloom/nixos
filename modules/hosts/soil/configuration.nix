{ lib, ... }: {
  flake.nixosModules.soilConfiguration = { pkgs, config, ... }: {
    imports = [ ./_hardware-configuration.nix ];

    networking.hostName = "soil";

    # Extra hardware setup
    hardware.deviceTree = {
      enable = true;
      name = "rockchip/rk3588s-rock-5c.dtb";
    };

    boot.initrd.availableKernelModules = [
      "dw_mmc_rockchip"
      "mmc_block"
    ];

    # Pin to LTS kernel
    boot.kernelPackages = lib.mkForce pkgs.linuxPackages;

    # Setup SOPS to point to the actual file
    sops.defaultSopsFile = ../../../secrets/soil.yaml;

    # Seteup ZFS
    networking.hostId = "d67abea8";
    my.zfs.ssd = true;
    boot.zfs.extraPools = [ "tank" ];

    # Setup NFS
    services.nfs.server.exports = ''
      /tank/media	192.168.178.42(rw,sync,no_subtree_check) 100.92.252.12(rw,sync,no_subtree_check)
      /tank/immich	192.168.178.42(rw,sync,no_subtree_check) 100.92.252.12(rw,sync,no_subtree_check)
    '';

    systemd.services.nfs-server = {
      after = [ "zfs-mount.service" ];
      requires = [ "zfs-mount.service" ];
    };
  };
}
