{ ... }: {
  flake.nixosModules.moonflowerConfiguration = { pkgs, ... }: {
    imports = [ ./_hardware-configuration.nix ];

    networking.hostName = "moonflower";

    # Setup SOPS to point to the actual file
    sops.defaultSopsFile = ../../../secrets/moonflower.yaml;

    # Steamdeck options
    my.steamdeck.desktopSession = "plasma";
    my.steamdeck.decky.enable = true;
  };
}
