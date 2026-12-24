{ self, ... }:
{
  flake.nixosModules.git-mirror =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.my.git-mirror;
      knownHosts = pkgs.writeText "github-known-hosts" ''
        github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl
      '';
    in
    {
      options.my.git-mirror.repos = lib.mkOption {
        default = { };
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              from = lib.mkOption { type = lib.types.str; };
              to = lib.mkOption { type = lib.types.str; };
            };
          }
        );
      };

      config = {
        sops.secrets.github-mirror-key = { };

        systemd.services.git-mirror = {
          path = [
            pkgs.git
            pkgs.openssh
          ];
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          serviceConfig = {
            Type = "oneshot";
            DynamicUser = true;
            StateDirectory = "git-mirror";
            WorkingDirectory = "/var/lib/git-mirror";
            LoadCredential = "key:${config.sops.secrets.github-mirror-key.path}";
          };
          script = ''
            export GIT_SSH_COMMAND="ssh -i $CREDENTIALS_DIRECTORY/key -o IdentitiesOnly=yes -o UserKnownHostsFile=${knownHosts}"
            status=0

            mirror() {
              [ -d "$1" ] || git clone --mirror "$2" "$1" || return 1
              git -C "$1" remote set-url origin "$2" &&
              git -C "$1" fetch --prune origin &&
              git -C "$1" push --prune "$3" '+refs/heads/*:refs/heads/*' '+refs/tags/*:refs/tags/*'
            }

            ${lib.concatStrings (
              lib.mapAttrsToList (name: repo: ''
                mirror ${
                  lib.escapeShellArgs [
                    name
                    repo.from
                    repo.to
                  ]
                } || status=1
              '') cfg.repos
            )}
            exit $status
          '';
        };

        systemd.timers.git-mirror = {
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnBootSec = "5min";
            OnUnitActiveSec = "15min";
          };
        };
      };
    };
}
