{ self, lib, ... }:
let
  defaultRepo = "https://tangled.org/did:plc:b4bpdmf67tugkzz67h3cdzu6";

  mkRebuild =
    pkgs: repo:
    pkgs.writeShellApplication {
      name = "rebuild";
      runtimeInputs = [ pkgs.git ];
      text = ''
        flake="''${FLAKE:-$HOME/.nix}"
        remote="git+${repo}"

        if [ "$(uname)" = Darwin ]; then
          rebuild_cmd=darwin-rebuild
          host="$(scutil --get LocalHostName 2>/dev/null || /usr/sbin/scutil --get LocalHostName)"
        else
          rebuild_cmd=nixos-rebuild
          host="$(uname -n)"
        fi

        if [ -d "$flake/.git" ]; then
          source="$flake"
        else
          source="$remote"
        fi

        step() {
          printf '\n\033[1;34m==> %s\033[0m\n' "$1"
        }

        run() {
          if [ -d "$flake/.git" ]; then
            step "Pulling latest changes" &&
              git -C "$flake" pull --ff-only &&
              step "Building and switching" &&
              sudo "$rebuild_cmd" switch --flake "$flake"
          else
            step "Fetching, building and switching" &&
              sudo "$rebuild_cmd" switch --flake "$remote" --refresh
          fi
        }

        printf '\033[1m── Rebuilding %s ──\033[0m\n' "$host"
        printf 'Source: %s\n' "$source"

        if run; then
          printf '\n\033[1;32m==> Done!\033[0m\n'
        else
          printf '\n\033[1;31m==> Failed\033[0m\n'
          exit 1
        fi
      '';
    };

  common = { pkgs, config, ... }: {
    options.my.nixos-repo = lib.mkOption {
      type = lib.types.str;
      default = defaultRepo;
    };

    config.environment.systemPackages = [
      (mkRebuild pkgs config.my.nixos-repo)
    ];
  };
in
{
  perSystem = { pkgs, ... }: {
    packages.rebuild = mkRebuild pkgs defaultRepo;
  };

  flake.nixosModules.rebuild = common;
  flake.darwinModules.rebuild = common;
}
