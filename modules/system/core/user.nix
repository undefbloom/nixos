{
  self,
  moduleWithSystem,
  lib,
  ...
}:
let
  common = moduleWithSystem (
    { self', ... }: { config, ... }: {
      options.my.user.name = lib.mkOption {
        type = lib.types.str;
        default = "lea";
      };

      config.users.users.${config.my.user.name} = {
        shell = self'.packages.zsh;
      };
    }
  );
in
{
  flake.nixosModules.user = { config, ... }: {
    imports = [ common ];

    options.my.user.description = lib.mkOption {
      type = lib.types.str;
      default = "Lea Anhalt";
    };

    config = {
      sops.secrets.user-password = {
        sopsFile = "${self}/secrets/user.yaml";
        neededForUsers = true;
      };

      users = {
        mutableUsers = false;

        groups = {
          media.gid = 5001;
          photos.gid = 5002;
        };

        users.${config.my.user.name} = {
          isNormalUser = true;
          hashedPasswordFile = config.sops.secrets.user-password.path;
          description = config.my.user.description;
          extraGroups = [
            "root"
            "wheel"
          ];
          openssh.authorizedKeys.keys = [
            # Orchid (MacBook)
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPgs7XcyM955HeXFHc87jCGzhZbuxsZpxg0QsIWDaoqm Orchid"

            # Dahlia (Windows)
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAII/phV2FxL1+joEwPGphAjbdEYBW1P8SVMMG/SLA0Miw Dahlia"

            # Primrose (Termius iOS)
            "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBBrm11sS8KEXo3QY6LsmGKjMyIETDeKFcECbmkpiRh3tvWoio0Gf55kDX0yenYtAYg1+0bbHeaJZQ4LtndabvCU="
          ];
        };
      };
    };
  };

  flake.darwinModules.user = { config, ... }: {
    imports = [ common ];
    system.primaryUser = config.my.user.name;
    users.users.${config.my.user.name}.home = "/Users/${config.my.user.name}";
  };
}
