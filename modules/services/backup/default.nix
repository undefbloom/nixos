{ self, ... }: {
  flake.nixosModules.backup =
    { config, lib, ... }:
    let
      host = config.networking.hostName;
      cfg = config.my.backup;
      units = lib.escapeShellArgs cfg.stopServices;
    in
    {
      options.my.backup.stopServices = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
      };

      config = {
        sops.secrets."restic/${host}/url".sopsFile = "${self}/secrets/backup.yaml";
        sops.secrets."restic/${host}/password".sopsFile = "${self}/secrets/backup.yaml";

        services.postgresqlBackup = lib.mkIf config.services.postgresql.enable {
          enable = true;
          compression = "none";
        };

        services.restic.backups.soil = {
          initialize = true;
          repositoryFile = config.sops.secrets."restic/${host}/url".path;
          passwordFile = config.sops.secrets."restic/${host}/password".path;
          paths = [
            "/var/lib"
            "/home"
            "/etc/ssh"
          ]
          ++ lib.optional config.services.postgresql.enable "/var/backup";
          exclude = [
            "/var/lib/postgresql"
            "/var/lib/systemd"
          ];
          extraBackupArgs = [ "--one-file-system" ];
          backupPrepareCommand = lib.optionalString (cfg.stopServices != [ ]) "systemctl stop ${units}";
          backupCleanupCommand = lib.optionalString (cfg.stopServices != [ ]) "systemctl start ${units}";
          timerConfig = {
            OnCalendar = "03:00";
            Persistent = true;
          };
        };
      };
    };
}
