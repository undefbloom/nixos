{ lib, inputs, ... }: {
  flake.nixosModules.tangled-server = { config, ... }: {
    imports = [ inputs.tangled.nixosModules.knot-rs ];

    options.my.tangled = {
      subdomain = lib.mkOption {
        type = lib.types.str;
        default = "weaver";
      };
      admin-dids = lib.mkOption {
        type = lib.types.listOf lib.types.str;
      };
    };

    config =
      let
        domain = config.my.domain;
        subdomain = config.my.tangled.subdomain;
      in
      {
        sops.secrets.tangled-knot-master-key = { };
        sops.templates.tangled.content = ''
          KNOT_MASTER_KEY="${config.sops.placeholder.tangled-knot-master-key}"
        '';

        services.tangled.knot-rs = {
          enable = true;
          environmentFile = config.sops.templates.tangled.path;
          settings = {
            git.object_format = "sha1";
            server = {
              hostname = "${subdomain}.${domain}";
              admins = config.my.tangled.admin-dids;
              ssh_listen_addr = "0.0.0.0:2222";
            };
            atproto.plc_directory = "https://plc.directory";
            lfs.store_path = "/var/lib/knot/lfs";
            contact.email = "lea@anhalt.me";
            xrpc = {
              trusted_proxy_header = "x-forwarded-for";
              trusted_proxies = config.my.trustedProxies;
            };
            sync.indexers =
              map
                (did: {
                  inherit did;
                  lxm = [ "com.atproto.sync.getRepo" ];
                })
                [
                  "did:web:mirror.tangled.network"
                  "did:web:mirror.next.tangled.org"
                ];
          };
        };

        # Reverse Proxy Setup
        my.proxy.${subdomain}.port = 5555;
        networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 2222 ];
      };
  };
}
