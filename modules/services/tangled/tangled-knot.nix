{ lib, inputs, ... }: {
  flake.nixosModules.tangled-knot = { config, options, ... }: {
    imports = [ inputs.tangled.nixosModules.knot-rs ];

    options.my.tangled.knot = {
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
        subdomain = config.my.tangled.knot.subdomain;
      in
      {
        my.tangled.knot.admin-dids = lib.optional (
          options.my.tangled ? spindle
        ) config.my.tangled.spindle.owner-did;

        sops.secrets.tangled-knot-master-key = { };
        sops.templates.tangled.content = ''
          KNOT_MASTER_KEY="${config.sops.placeholder.tangled-knot-master-key}"
        '';

        services.tangled.knot-rs = {
          enable = true;
          environmentFile = config.sops.templates.tangled.path;
          settings = {
            server = {
              hostname = "${subdomain}.${domain}";
              admins = config.my.tangled.knot.admin-dids;
              ssh_listen_addr = "0.0.0.0:2222";
            };
            atproto.plc_directory = "https://plc.directory";
            lfs.store_path = "/var/lib/knot/lfs";
            contact.email = "lea@anhalt.me";
            xrpc = {
              trusted_proxy_header = "x-forwarded-for";
              trusted_proxies = config.my.trustedProxies;
            };
          };
        };

        # Reverse Proxy Setup
        my.proxy.${subdomain}.port = 5555;
        networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 2222 ];
      };
  };
}
