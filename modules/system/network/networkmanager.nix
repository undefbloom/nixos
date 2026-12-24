{ ... }: {
  flake.nixosModules.networkmanager = { config, ... }: {
    networking.networkmanager.enable = true;
    users.users.${config.my.user.name}.extraGroups = [ "netowrkmanager" ];
  };
}
