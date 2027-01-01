{ lib, ... }: {
  flake.nixosModules.pocket-id =
    { config, ... }:
    {
      options.my.pocket-id = {
        subdomain = lib.mkOption {
          type = lib.types.str;
          default = "sprite";
        };
        port = lib.mkOption {
          type = lib.types.port;
          default = 1411;
        };
      };

      config =
        let
          domain = config.my.domain;
          subdomain = config.my.pocket-id.subdomain;
          port = config.my.pocket-id.port;
        in
        {
          sops.secrets.pocket-id-key.owner = config.services.pocket-id.user;

          services.pocket-id = {
            enable = true;
            credentials.ENCRYPTION_KEY = config.sops.secrets.pocket-id-key.path;
            settings = {
              APP_URL = "https://${subdomain}.${domain}";
              TRUST_PROXY = true;
              HOST = "127.0.0.1";
              PORT = port;
            };
          };

          my.proxy.${subdomain}.port = port;
        };
    };
}
