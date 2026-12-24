{ self, ... }:
let
  common = { pkgs, ... }: {
    environment.systemPackages = [
      self.packages.${pkgs.stdenv.hostPlatform.system}.rebuild
    ];
  };
in
{
  perSystem = { pkgs, ... }: {
    packages.rebuild = pkgs.writeShellApplication {
      name = "rebuild";
      runtimeInputs = [ pkgs.git ];
      text = ''
        flake="''${FLAKE:-$HOME/.nix}"
        remote="git+https://tangled.org/did:plc:b4bpdmf67tugkzz67h3cdzu6"

        if [ "$(uname)" = Darwin ]; then
          rebuild_cmd=darwin-rebuild
        else
          rebuild_cmd=nixos-rebuild
        fi

        run() {
          if [ -d "$flake/.git" ]; then
            git -C "$flake" pull --ff-only &&
              sudo "$rebuild_cmd" switch --flake "$flake"
          else
            sudo "$rebuild_cmd" switch --flake "$remote" --refresh
          fi
        }

        if run; then
          printf '\033[42;30m Done! \033[0m\n'
        else
          printf '\033[41;97m Failed \033[0m\n'
          exit 1
        fi
      '';
    };
  };

  flake.nixosModules.rebuild = common;
  flake.darwinModules.rebuild = common;
}
