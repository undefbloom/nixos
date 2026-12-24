{ self, ... }:
{
  flake.nixosModules.caddy-portal =
    { config, lib, ... }:
    let
      cfg = config.my.caddy-portal;
      domain = config.my.domain;
    in
    {
      imports = [ self.nixosModules.caddy ];

      options.my.caddy-portal = {
        proxies = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = { };
          description = "subdomain -> upstream (host:port)";
        };
        tempRedirects = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = { };
          description = "source hostname -> target URL (temporary)";
        };
        onDemand = lib.mkOption {
          default = null;
          type = lib.types.nullOr (
            lib.types.submodule {
              options = {
                ask = lib.mkOption { type = lib.types.str; };
                proxies = lib.mkOption {
                  type = lib.types.attrsOf lib.types.str;
                  default = { };
                };
              };
            }
          );
        };
      };

      config = {
        services.caddy.globalConfig = lib.mkIf (cfg.onDemand != null) ''
          on_demand_tls {
            ask ${cfg.onDemand.ask}
          }
        '';

        services.caddy.virtualHosts =
          (lib.mapAttrs' (
            n: up:
            lib.nameValuePair "${n}.${domain}" {
              extraConfig = "reverse_proxy ${up}";
            }
          ) cfg.proxies)
          // (lib.mapAttrs' (
            from: to:
            lib.nameValuePair from {
              extraConfig = "redir ${to} temporary";
            }
          ) cfg.tempRedirects)
          // lib.optionalAttrs (cfg.onDemand != null) (
            lib.mapAttrs' (
              n: up:
              lib.nameValuePair "${n}.${domain}" {
                extraConfig = ''
                  tls {
                    on_demand
                  }
                  reverse_proxy ${up}
                '';
              }
            ) cfg.onDemand.proxies
          );

        networking.firewall.allowedTCPPorts = [
          80
          443
        ];
      };
    };
}
