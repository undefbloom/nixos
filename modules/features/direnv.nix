{ inputs, moduleWithSystem, ... }:
let
  common = moduleWithSystem (
    { pkgs, self', ... }: {
      programs.direnv = {
        enable = true;
        package = self'.packages.direnv;
      };
    }
  );
in
{
  perSystem = { pkgs, lib, ... }: {
    packages.direnv = inputs.wrappers.wrappers.direnv.wrap {
      inherit pkgs;
      silent = true;
    };
  };

  flake.nixosModules.direnv = common;
  flake.darwinModules.direnv = common;
}
