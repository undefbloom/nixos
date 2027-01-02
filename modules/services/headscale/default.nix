{ lib, ... }: {
  flake.nixosModules.headscale = { config, ... }: {
    options.my = {
      headscale = {
        subdomain = lib.mkOption {
          type = lib.types.str;
          default = "ant";
        };
        port = lib.mkOption {
          type = lib.types.port;
          default = 8080;
        };
      };

      headplane = {
        port = lib.mkOption {
          type = lib.types.port;
          default = 3000;
        };
      };
    };

    config =
      let
        subdomain = config.my.headscale.subdomain;
        domain = config.my.domain;
        port = config.my.headscale.port;
        headplane-port = config.my.headplane.port;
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

        sops.secrets = lib.genAttrs [ "headplane-cookie" "headplane-api-key" "headplane-oidc-secret" ] (_: {
          owner = config.services.headscale.user;
          group = config.services.headscale.group;
          restartUnits = [ "headplane.service" ];
        });

        services.headplane = {
          enable = true;

          settings = {
            integrations.agent.enable = true;

            server = {
              host = "127.0.0.1";
              base_url = "https://${subdomain}.${domain}";
              port = headplane-port;
              cookie_secret_path = config.sops.secrets.headplane-cookie.path;
            };

            headscale = {
              url = "http://127.0.0.1:${toString port}";
              config_path = config.services.headscale.configFile;
              headscale.api_key_path = config.sops.secrets.headplane-api-key.path;
            };

            oidc = {
              enable = true;
              issuer = "https://spirit.undefbloom.com";
              client_id = "73b17b18-6753-4fe1-a3c5-a1a70de3955f";
              client_secret_path = config.sops.secrets.headplane-oidc-secret.path;
              use_pkce = true;
            };
          };
        };

        services.caddy.virtualHosts."${subdomain}.${domain}".extraConfig = ''
          handle /admin* {
            reverse_proxy 127.0.0.1:${toString headplane-port}
          }
          handle {
            reverse_proxy 127.0.0.1:${toString port}
          }
        '';
      };
  };
}
