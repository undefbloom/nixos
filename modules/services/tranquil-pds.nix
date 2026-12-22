{ lib, ... }: {
  flake.nixosModules.tranquil-pds = { config, ... }: {
    options.my.tranquil-pds.subdomain = lib.mkOption {
      type = lib.types.str;
      default = "snail";
    };

    config =
      let
        subdomain = config.my.tranquil-pds.subdomain;
        domain = config.my.domain;
      in
      {
        sops.secrets.tranquil-pds-jwt-secret = { };
        sops.secrets.tranquil-pds-dpop-secret = { };
        sops.secrets.tranquil-pds-master-key = { };
        sops.secrets.tranquil-pds-discord-bot-token = { };

        sops.templates.tranquil-pds.content = ''
          jwt_secret = "${config.sops.placeholder.tranquil-pds-jwt-secret}"
          dpop_secret = "${config.sops.placeholder.tranquil-pds-dpop-secret}"
          master_key = "${config.sops.placeholder.tranquil-pds-master-key}"
        '';

        services.tranquil-pds = {
          enable = true;
          database.createLocally = true;
          settings = {
            server.hostname = "${subdomain}.${domain}";
            discord.bot_token = "${config.sops.secrets.tranquil-pds-discord-bot-token}";
          };
          environmentFiles = [ config.sops.templates.tranquil-pds.path ];
        };

        # Reverse proxy setup
        my.proxy.${subdomain}.port = config.services.tranquil-pds.settings.server.port;
      };
  };
}
