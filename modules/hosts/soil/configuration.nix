{ ... }: {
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

    # Setup SOPS to point to the actual file
    sops.defaultSopsFile = ../../../secrets/soil.yaml;
  };
}
