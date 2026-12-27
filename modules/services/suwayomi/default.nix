{ lib, ... }: {
  flake.nixosModules.suwayomi = { config, pkgs, ... }: {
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
        users = {
          users = {
            suwayomi = {
              isSystemUser = true;
              group = "suwayomi";
              extraGroups = [ "manga" ];
            };

            # Add main user to "manga" group as well
            ${config.my.user.name}.extraGroups = [ "manga" ];
          };
        };

        sops.secrets.suwayomi-password.owner = "suwayomi";

        services.suwayomi-server = {
          enable = true;

          # Manually updated to newer package version since nixpkgs is behind
          package = pkgs.suwayomi-server.overrideAttrs (_: rec {
            version = "2.4.2373";
            src = pkgs.fetchurl {
              url = "https://github.com/Suwayomi/Suwayomi-Server/releases/download/v${version}/Suwayomi-Server-v${version}.jar";
              hash = "sha256-r5/rIK+dfr6eMHaebG68f8erHERziNQuAoCx2l/ge/0=";
            };
          });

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

            downloadConversions."image/avif" = {
              target = "image/jpeg";
              compressionLevel = 0.9;
            };
          };
        };

        systemd.services.suwayomi-server.unitConfig.RequiresMountsFor = "/mnt/soil/manga";
        my.proxy.${subdomain}.port = port;
      };
  };
}
