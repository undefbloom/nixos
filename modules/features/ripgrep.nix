{ inputs, moduleWithSystem, ... }:
let
  common = moduleWithSystem (
    { self', ... }: {
      environment.systemPackages = [ self'.packages.direnv ];
    }
  );
in
{
  perSystem = { pkgs, lib, ... }: {
    packages.ripgrep = inputs.wrappers.wrappers.ripgrep.wrap {
      inherit pkgs;
    };
  };

  flake.nixosModules.ripgrep = common;
  flake.darwinModules.ripgrep = common;
}
