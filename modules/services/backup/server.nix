{ self, ... }: {
  flake.nixosModules.backup-server =
    { config, lib, ... }:
    let
      hosts = [
        "greenhouse"
        "arbor"
      ];
      dir = "/tank/backups/restic";
    in
    {
      sops.secrets = {
        "restic/htpasswd" = {
          sopsFile = "${self}/secrets/backup.yaml";
          owner = "restic";
        };
      }
      // lib.listToAttrs (
        map (
          h:
          lib.nameValuePair "restic/${h}/password" {
            sopsFile = "${self}/secrets/backup.yaml";
            owner = "restic";
          }
        ) hosts
      );

      services.restic.server = {
        enable = true;
        dataDir = dir;
        listenAddress = "8000";
        appendOnly = true;
        privateRepos = true;
        htpasswd-file = config.sops.secrets."restic/htpasswd".path;
      };

      services.restic.backups = lib.genAttrs hosts (h: {
        user = "restic";
        repository = "${dir}/${h}";
        passwordFile = config.sops.secrets."restic/${h}/password".path;
        pruneOpts = [
          "--keep-within-daily 7d"
          "--keep-within-weekly 1m"
          "--keep-within-monthly 3m"
        ];
        timerConfig = {
          OnCalendar = "06:00";
          Persistent = true;
        };
      });

      networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 8000 ];
      systemd.services.restic-rest-server.unitConfig.RequiresMountsFor = dir;
    };
}
