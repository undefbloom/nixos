{ self, lib, ... }: {
  flake.nixosModules.radicale = { config, pkgs, ... }: {
    options.my.radicale = {
      subdomain = lib.mkOption {
        type = lib.types.str;
        default = "cuckoo";
      };
      port = lib.mkOption {
        type = lib.types.port;
        default = 5232;
      };
    };

    config =
      let
        domain = config.my.domain;
        subdomain = config.my.radicale.subdomain;
        port = config.my.radicale.port;
      in
      {
        sops.secrets.radicale-smtp-password.owner = "radicale";
        sops.secrets.radicale-htpasswd = {
          owner = "radicale";
          restartUnits = [ "radicale.service" ];
        };

        services.radicale = {
          enable = true;
          package = pkgs.radicale.overridePythonAttrs (old: {
            dependencies = (old.dependencies or [ ]) ++ [ pkgs.python3Packages.hypercorn ];
          });

          settings = {
            server = {
              type = "hypercorn";
              hosts = [ "0.0.0.0:${toString port}" ];
            };

            auth = {
              type = "htpasswd";
              htpasswd_filename = config.sops.secrets.radicale-htpasswd.path;
              htpasswd_encryption = "bcrypt";
              lc_username = true;
              delay = 2;
            };

            storage.predefined_collections = builtins.toJSON {
              def-calendar = {
                "D:displayname" = "Calendar";
                "C:supported-calendar-component-set" = "VEVENT";
                tag = "VCALENDAR";
              };

              def-tasks = {
                "D:displayname" = "Tasks";
                "C:supported-calendar-component-set" = "VTODO";
                tag = "VCALENDAR";
              };

              def-addressbook = {
                "D:displayname" = "Contacts";
                tag = "VADDRESSBOOK";
              };
            };

            hook = {
              type = "email";
              smtp_server = "smtp.resend.com";
              smtp_port = 587;
              smtp_security = "starttls";
              smtp_username = "resend";
              smtp_password_file = config.sops.secrets.radicale-smtp-password.path;
              from_email = "calendar@${subdomain}.undefbloom.com";
              itip_enabled = true;
              itip_organizer_is_username = true;
              itip_owner_reply_to = true;
            };

            sharing = {
              type = "csv";
              collection_by_token = true;
              permit_create_token = true;
            };
          };
        };

        my.proxy.${subdomain}.port = port;
      };
  };
}
