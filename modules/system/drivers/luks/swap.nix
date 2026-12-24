{
  flake.nixosModules.luks-swap =
    { config, lib, ... }:
    let
      prefix = "/dev/mapper/luks-";
      uuids = map (lib.removePrefix prefix) (
        lib.filter (lib.hasPrefix prefix) (map (s: s.device) config.swapDevices)
      );
    in
    {
      boot.initrd.luks.devices = lib.listToAttrs (
        map (
          uuid:
          lib.nameValuePair "luks-${uuid}" {
            device = "/dev/disk/by-uuid/${uuid}";
          }
        ) uuids
      );
    };
}
