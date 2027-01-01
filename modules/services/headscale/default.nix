{ lib, ... }: {
  flake.nixosModules.headscale = { config, ... }: {
    options.my.headscale = {
      subdomain = lib.mkOption {
        type = lib.types.str;
        default = "ant";
      };
      port = lib.mkOption {
        type = lib.types.port;
        default = 8080;
      };
      withWebUi = lib.mkOption {
        type = lib.types.bool;
        default = true;
      };
    };

    config =
      let
        subdomain = config.my.headscale.subdomain;
        domain = config.my.domain;
        port = config.my.headscale.port;
        withWebUi = config.my.headscale.withWebUi;
      in
      {
        services.headscale = {
          enable = true;
          port = port;
          settings = {
            server_url = "https://${subdomain}.${domain}";
            dns = {
              magic_dns = true;
              base_domain = "garden.internal";
              override_local_dns = false;
            };
            policy = {
              mode = "file";
              path = ./policy.hujson;
            };
          };
        };

        sops.secrets.headplane-cookie = { };

        services.headplane = {
          enable = true;
          settings = {
            server = {
              host = "127.0.0.1";
              port = 3000;
              cookie_secret_path = config.sops.secrets.headplane-cookie.path;
            };
            headscale = {
              url = "http://127.0.0.1:${toString port}";
              config_path = config.services.headscale.configFile;
            };
          };
        };

        my.caddy-edge.proxies.${subdomain} = "127.0.0.1:${toString port}";
      };
  };
}
