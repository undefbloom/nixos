{
  self,
  moduleWithSystem,
  lib,
  ...
}:
{
  flake.nixosModules.caddy-internal = moduleWithSystem (
    { pkgs, ... }: { config, ... }: {
      imports = [ self.nixosModules.caddy ];

      options.my.proxy = lib.mkOption {
        default = { };
        type = lib.types.attrsOf (
          lib.types.submodule (
            { name, ... }: {
              options = {
                subdomain = lib.mkOption {
                  type = lib.types.str;
                  default = name;
                };
                port = lib.mkOption {
                  type = lib.types.port;
                  default = 0;
                };
                socket = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                };
                root = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                };
                public = lib.mkOption {
                  type = lib.types.bool;
                  default = true;
                };
              };
            }
          )
        );
      };

      config = {
        services.caddy = {
          package = pkgs.caddy.withPlugins {
            plugins = [ "github.com/caddy-dns/cloudflare@v0.2.4" ];
            hash = "sha256-i43rOra4tvTQJzl9Zw+yQTLYwt37XxJWzsU9YG9Jev8=";
          };
          environmentFile = config.sops.secrets."caddy-env".path;
          globalConfig = lib.mkIf (config.my.trustedProxies != [ ]) ''
            servers { trusted_proxies static ${lib.concatStringsSep " " config.my.trustedProxies} }
            	'';

          virtualHosts = lib.mkMerge (
            lib.mapAttrsToList (
              _: svc:
              let
                subdomain = svc.subdomain;
                domain = config.my.domain;
                upstream =
                  if svc.socket != null then
                    ''
                      root * ${lib.optionalString (svc.root != null) svc.root}
                      php_fastcgi unix/${svc.socket}
                      file_server
                    ''
                  else
                    "reverse_proxy 127.0.0.1:${toString svc.port}";
              in
              {
                "${subdomain}.internal.${domain}, ${subdomain}.local.${domain}".extraConfig = ''
                  tls { dns cloudflare {env.CF_API_TOKEN} }
                  ${upstream}
                '';
              }
              // lib.optionalAttrs svc.public {
                "http://${subdomain}.${domain}".extraConfig = upstream;
              }
            ) config.my.proxy
          );
        };

        sops.secrets."caddy-env" = { };
        networking.firewall.allowedTCPPorts = [ 443 ];
      };
    }
  );
}
