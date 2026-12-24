{
  flake.nixosModules.tpm-unlock = { lib, ... }: {
    options.boot.initrd.luks.devices = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          config.crypttabExtraOpts = [ "tpm2-device=auto" ];
        }
      );
    };

    config = {
      security.tpm2.enable = true;
      boot.initrd.systemd.enable = true;
    };
  };
}
