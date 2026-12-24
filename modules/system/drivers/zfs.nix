{ lib, ... }: {
  flake.nixosModules.zfs = { pkgs, config, ... }: {
    options.my.zfs = {
      ssd = lib.mkOption {
        type = lib.types.bool;
        default = false;
      };
    };

    config = {
      boot.supportedFilesystems = [ "zfs" ];
      boot.zfs.package = pkgs.zfs_unstable;
      boot.zfs.forceImportRoot = false;

      services.zfs.autoScrub.enable = true;
      services.zfs.trim.enable = config.my.zfs.ssd;
    };
  };
}
