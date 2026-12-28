{ lib, ... }:
let
  defaults = {
    repo = "https://tangled.org/did:plc:b4bpdmf67tugkzz67h3cdzu6";
    dirs = [
      "$HOME/.nix"
      "/etc/nixos"
    ];
  };

  mkRebuild =
    pkgs:
    { repo, dirs }:
    pkgs.writeShellApplication {
      name = "rebuild";
      runtimeInputs = [ pkgs.git ];
      text = ''
        remote="git+${repo}"
        candidates=(${lib.concatMapStringsSep " " (d: ''"${d}"'') dirs})
        if [ -n "''${FLAKE:-}" ]; then
          candidates=("$FLAKE")
        fi

        flake=""
        for dir in "''${candidates[@]}"; do
          if [ -e "$dir/.git" ] && [ -f "$dir/flake.nix" ]; then
            flake="$dir"
            break
          fi
        done

        if [ "$(uname)" = Darwin ]; then
          rebuild_cmd=darwin-rebuild
          host="$(scutil --get LocalHostName 2>/dev/null || /usr/sbin/scutil --get LocalHostName)"
        else
          rebuild_cmd=nixos-rebuild
          host="$(uname -n)"
        fi

        step() {
          printf '\n\033[1;34m==> %s\033[0m\n' "$1"
        }

        run() {
          if [ -n "$flake" ]; then
            git_cmd=(git)
            if [ ! -w "$flake/.git" ]; then
              git_cmd=(sudo "$(command -v git)")
            fi
            step "Pulling latest changes" &&
              "''${git_cmd[@]}" -C "$flake" pull --ff-only &&
              step "Building and switching" &&
              sudo "$rebuild_cmd" switch --flake "$flake"
          else
            step "Fetching, building and switching" &&
              sudo "$rebuild_cmd" switch --flake "$remote" --refresh
          fi
        }

        printf '\033[1m── Rebuilding %s ──\033[0m\n' "$host"
        printf 'Source: %s\n' "''${flake:-$remote}"

        if run; then
          printf '\n\033[1;32m==> Done!\033[0m\n'
        else
          printf '\n\033[1;31m==> Failed\033[0m\n'
          exit 1
        fi
      '';
    };

  common = { pkgs, config, ... }: {
    options.my.nixos-repo = {
      url = lib.mkOption {
        type = lib.types.str;
        default = defaults.repo;
      };
      dirs = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = defaults.dirs;
        description = "Local clones to try, in order. $HOME is expanded at runtime.";
      };
    };

    config.environment.systemPackages = [
      (mkRebuild pkgs {
        repo = config.my.nixos-repo.url;
        inherit (config.my.nixos-repo) dirs;
      })
    ];
  };
in
{
  perSystem = { pkgs, ... }: {
    packages.rebuild = mkRebuild pkgs defaults;
  };

  flake.nixosModules.rebuild = common;
  flake.darwinModules.rebuild = common;
}
