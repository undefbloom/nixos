{ ... }:
let
  common = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [ umu-launcher ];
  };
in
{
  flake.nixosModules.umu-launcher = common;
  flake.darwinModules.umu-launcher = common;
}
