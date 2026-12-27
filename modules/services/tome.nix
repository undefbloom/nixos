{ self, lib, ... }: {
  flake.nixosModules.tome = { config, ... }: {
    options.my.tome = {
      subdomain = lib.mkOption {
        type = lib.types.str;
        default = "dormouse";
      };
      port = lib.mkOption {
        type = lib.types.port;
        default = 8083;
      };
    };

    config =
      let
        domain = config.my.domain;
        subdomain = config.my.tome.subdomain;
        port = config.my.tome.port;
      in
      {
        # Add main user to "books" group as well
        users.users.${config.my.user.name}.extraGroups = [ "books" ];

        sops.secrets.tome-secret-key.sopsFile = "${self}/secrets/greenhouse.yaml";
        sops.templates.tome.content = ''
          TOME_SECRET_KEY=${config.sops.placeholder.tome-secret-key}
        '';

        virtualisation.oci-containers = {
          backend = "podman";
          containers.tome = {
            image = "ghcr.io/bndct-devops/tome:latest";
            ports = [ "127.0.0.1:${toString port}:8080" ];
            volumes = [
              "/var/lib/tome/data:/data"
              "/mnt/soil/books/library:/books"
              "/mnt/soil/books/bindery:/bindery"
            ];
            environment = {
              PUID = "1000";
              PGID = "${toString config.users.groups.books.gid}";
              TOME_PUBLIC_URL = "https://${subdomain}.${domain}";
            };
            environmentFiles = [ config.sops.templates.tome.path ];
          };
        };

        systemd.services.podman-dormouse.unitConfig.RequiresMountsFor = "/mnt/soil/books";
        systemd.tmpfiles.rules = map (d: "d /var/lib/tome${d} 0750 1000 1000 -") [
          ""
          "/data"
        ];

        my.proxy.${subdomain}.port = port;
      };
  };
}
