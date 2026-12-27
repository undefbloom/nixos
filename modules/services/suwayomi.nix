{ lib, ... }: {
  flake.nixosModules.suwayomi = { config, ... }: {
    options.my.suwayomi = {
      subdomain = lib.mkOption {
        type = lib.types.str;
        default = "cricket";
      };
      port = lib.mkOption {
        type = lib.types.port;
        default = 4567;
      };
    };

    config =
      let
        subdomain = config.my.suwayomi.subdomain;
        port = config.my.suwayomi.port;
      in
      {
        sops.secrets.suwayomi-password.owner = "suwayomi";

        services.suwayomi-server = {
          enable = true;
          settings.server = {
            port = port;
            downloadAsCbz = true;
            downloadsPath = "/mnt/soil/manga";

            autoDownloadNewChapters = true;
            excludeEntryWithUnreadChapters = false;
            globalUpdateInterval = 12;

            basicAuthEnabled = true;
            basicAuthUsername = config.my.user.name;
            basicAuthPasswordFile = config.sops.secrets.suwayomi-password.path;
          };
        };

        systemd.services.suwayomi-server.unitConfig.RequiresMountsFor = "/mnt/soil/manga";
        my.proxy.${subdomain}.port = port;
      };
  };
}
