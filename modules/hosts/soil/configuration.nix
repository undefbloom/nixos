{ self, lib, ... }: {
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
    sops.defaultSopsFile = "${self}/secrets/soil.yaml";

    # Seteup ZFS
    networking.hostId = "d67abea8";
    my.zfs.ssd = true;
    boot.zfs.extraPools = [ "tank" ];

    # Setup NFS
    services.nfs.server.exports = ''
      /tank/media   192.168.178.42(rw,sync,no_subtree_check) 100.92.252.12(rw,sync,no_subtree_check)
      /tank/immich  192.168.178.42(rw,sync,no_subtree_check) 100.92.252.12(rw,sync,no_subtree_check)
      /tank/books   192.168.178.42(rw,sync,no_subtree_check) 100.92.252.12(rw,sync,no_subtree_check)
    '';

    systemd.services.nfs-server = {
      after = [ "zfs-mount.service" ];
      requires = [ "zfs-mount.service" ];
    };

    # Setup samba
    services.samba.settings.media = {
      path = "/tank/media";
      "valid users" = config.my.user.name;
      "force user" = config.my.user.name;
      "force group" = "media";
      "read only" = "no";
      "create mask" = "0664";
      "directory mask" = "2775";
    };

    services.samba.settings.books = {
      path = "/tank/books";
      "valid users" = config.my.user.name;
      "force user" = config.my.user.name;
      "force group" = "books";
      "read only" = "no";
      "create mask" = "0664";
      "directory mask" = "2775";
    };

    systemd.services.samba-smbd = {
      after = [ "zfs-mount.service" ];
      requires = [ "zfs-mount.service" ];
    };

    # Assign groups for samba to work
    users.users.${config.my.user.name}.extraGroups = [
      "media"
      "photos"
      "books"
    ];
  };
}
