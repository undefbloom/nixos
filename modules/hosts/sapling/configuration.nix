{ ... }: {
  flake.nixosModules.saplingConfiguration = { pkgs, ... }: {
    imports = [ ./_hardware-configuration.nix ];

    networking.hostName = "sapling";

    services.qemuGuest.enable = true;
    services.spice-vdagentd.enable = true;
    hardware.graphics.enable = true;
  };
}
