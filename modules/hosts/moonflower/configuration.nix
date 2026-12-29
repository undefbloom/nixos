{ ... }: {
  flake.nixosModules.moonflowerConfiguration = { pkgs, ... }: {
    imports = [ ./_hardware-configuration.nix ];

    networking.hostName = "moonflower";
    environment.variables.HOST_ICON = "";

    # Steamdeck options
    my.steamdeck.desktopSession = "plasma";
    my.steamdeck.decky.enable = true;
  };
}
