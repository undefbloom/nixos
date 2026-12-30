{ inputs, lib, ... }: {
  flake.nixosModules.tangled-spindle = { config, ... }: {
    imports = [ inputs.tangled.nixosModules.spindle ];
    options.my.tangled.spindle = {
      subdomain = lib.mkOption {
        type = lib.types.str;
        default = "silkworm";
      };
      owner-did = lib.mkOption {
        type = lib.types.str;
      };
    };

    config =
      let
        domain = config.my.domain;
        subdomain = config.my.tangled.spindle.subdomain;
      in
      {
        sops.secrets.tangled-spindle-key = { };

        services.tangled.spindle = {
          enable = true;
          server = {
            hostname = "${subdomain}.${domain}";
            owner = config.my.tangled.spindle.owner-did;
          };
          keyPath = config.sops.secrets.tangled-spindle-key.path;
          contact.email = "lea@anhalt.me";
          artifactStores.s3.bucket = "";
        };

        systemd.tmpfiles.rules = [
          "L+ /var/lib/spindle/images/nixos - - - - ${inputs.tangled.packages.x86_64-linux.spindle-nixos-image}"
        ];

        my.proxy.${subdomain}.port = 6555;
      };
  };
}
