{ moduleWithSystem, lib, ... }: {
  flake.nixosModules.trusted-proxies = moduleWithSystem (
    { ... }: {
      options.my.trustedProxies = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
      };
    }
  );
}
