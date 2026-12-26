{ inputs, moduleWithSystem, ... }:
let
  common = moduleWithSystem (
    { pkgs, self', ... }: {
      nixpkgs.overlays = [
        (final: prev: {
          zsh = self'.packages.zsh;
        })
      ];

      programs.zsh = {
        enable = true;
        promptInit = "";
        interactiveShellInit = ''
          hyfetch
        '';
      };
    }
  );
in
{
  perSystem = { pkgs, lib, ... }: {
    packages.zsh = inputs.wrappers.wrappers.zsh.wrap {
      inherit pkgs;
    };
  };

  flake.nixosModules.zsh = common;
  flake.darwinModules.zsh = common;
}
