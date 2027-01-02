{ lib, ... }: {
  flake.nixosModules.tranquil-pds = { config, ... }: {
    options.my.tranquil-pds = {
      subdomain = lib.mkOption {
        type = lib.types.str;
        default = "snail";
      };
      email = {
        address-name = lib.mkOption {
          type = lib.types.str;
          default = "noreply";
        };
        display-name = lib.mkOption {
          type = lib.types.str;
          default = "Snail PDS";
        };
      };
    };

    config =
      let
        subdomain = config.my.tranquil-pds.subdomain;
        domain = config.my.domain;
        email-address-name = config.my.tranquil-pds.email.address-name;
        email-display-name = config.my.tranquil-pds.email.display-name;
      in
      {
        sops.secrets.tranquil-pds-jwt-secret = { };
        sops.secrets.tranquil-pds-dpop-secret = { };
        sops.secrets.tranquil-pds-master-key = { };
        sops.secrets.tranquil-pds-discord-bot-token = { };
        sops.secrets.tranquil-pds-sso-client-secret.restartUnits = [ "tranquil-pds.service" ];

        sops.templates.tranquil-pds.content = ''
          JWT_SECRET="${config.sops.placeholder.tranquil-pds-jwt-secret}"
          DPOP_SECRET="${config.sops.placeholder.tranquil-pds-dpop-secret}"
          MASTER_KEY="${config.sops.placeholder.tranquil-pds-master-key}"
          DISCORD_BOT_TOKEN=${config.sops.placeholder.tranquil-pds-discord-bot-token}
          SSO_OIDC_CLIENT_SECRET=${config.sops.placeholder.tranquil-pds-sso-client-secret}
        '';

        services.tranquil-pds = {
          enable = true;
          database.createLocally = true;
          settings = {
            server.hostname = "${subdomain}.${domain}";

            email = {
              from_address = "${email-address-name}@${subdomain}.${domain}";
              from_name = email-display-name;
            };

            sso.oidc = {
              enabled = true;
              client_id = "3ccf588a-5fe4-4277-90a3-8f7730380c37";
              client_secret = "overridden-by-environment";
              issuer = "https://spirit.undefbloom.com";
              display_name = "Spirit";
            };
          };
          environmentFiles = [ config.sops.templates.tranquil-pds.path ];
        };

        # Reverse proxy setup
        my.proxy.${subdomain}.port = config.services.tranquil-pds.settings.server.port;
        my.proxy."*.${subdomain}".port = config.services.tranquil-pds.settings.server.port;
      };
  };
}
