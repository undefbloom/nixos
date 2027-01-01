{ lib, ... }: {
  flake.nixosModules.gatus = { config, ... }: {
    options.my.gatus = {
      subdomain = lib.mkOption {
        type = lib.types.str;
        default = "blackbird";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8086;
      };
    };

    config =
      let
        subdomain = config.my.gatus.subdomain;
        port = config.my.gatus.port;
      in
      {
        services.gatus = {
          enable = true;
          settings = {
            web.port = port;
            storage = {
              type = "sqlite";
              path = "/var/lib/gatus/data.db";
            };
            endpoints = [
              {
                name = "Ant (Headscale)";
                url = "https://ant.undefbloom.com";
                interval = "2m";
                conditions = [ "[STATUS] == 200" ];
              }
              {
                name = "Spirit (Pocket ID)";
                url = "https://spirit.undefbloom.com";
                interval = "2m";
                conditions = [ "[STATUS] == 200" ];
              }
              {
                name = "Firefly (Jellyfin)";
                url = "https://firefly.undefbloom.com";
                interval = "2m";
                conditions = [ "[STATUS] == 200" ];
              }
              {
                name = "Owl (Seerr)";
                url = "https://owl.undefbloom.com";
                interval = "2m";
                conditions = [ "[STATUS] == 200" ];
              }
              {
                name = "Magpie (Immich)";
                url = "https://magpie.undefbloom.com";
                interval = "2m";
                conditions = [ "[STATUS] == 200" ];
              }
              {
                name = "Snail (TranquilPDS)";
                url = "https://snail.undefbloom.com";
                interval = "2m";
                conditions = [ "[STATUS] == 200" ];
              }
              {
                name = "Weaver (Tangled Knot)";
                url = "https://weaver.undefbloom.com";
                interval = "2m";
                conditions = [ "[STATUS] == 200" ];
              }
              {
                name = "Silkworm (Tangled Spindle)";
                url = "https://silkworm.undefbloom.com";
                interval = "2m";
                conditions = [ "[STATUS] == 200" ];
              }
              {
                name = "Cuckoo (Radicale)";
                url = "https://cuckoo.undefbloom.com";
                interval = "2m";
                conditions = [ "[STATUS] == 200" ];
              }
              {
                name = "Dormouse (Tome)";
                url = "https://dormouse.undefbloom.com";
                interval = "2m";
                conditions = [ "[STATUS] == 200" ];
              }
              {
                name = "Cricket (Suwayomi)";
                url = "https://cricket.undefbloom.com";
                interval = "2m";
                conditions = [ "[STATUS] == 200" ];
              }
            ];
          };
        };

        my.caddy-edge.proxies.${subdomain} = "127.0.0.1:${toString port}";
      };
  };
}
