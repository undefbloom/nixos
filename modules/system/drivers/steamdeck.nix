{ lib, inputs, ... }: {
  flake.nixosModules.steamdeck = { config, ... }: {
    imports = [ inputs.jovian.nixosModules.default ];

    options.my.steamdeck = {
      decky.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
      };
      desktopSession = lib.mkOption {
        type = with lib.types; nullOr str;
        default = null;
      };
    };

    config = {
      jovian = {
        devices.steamdeck = {
          enable = true;
          autoUpdate = true;
        };

        hardware = {
          has.amd.gpu = true;
          valve.enable = true;
        };

        steam = {
          enable = true;
          autoStart = true;
          desktopSession = config.my.steamdeck.desktopSession;
          user = config.my.user.name;
        };

        steamos.useSteamOSConfig = true;
        decky-loader.enable = config.my.steamdeck.decky.enable;
      };

      users.users.${config.my.user.name}.extraGroups = [
        "video"
        "audio"
        "input"
      ];
    };
  };
}
