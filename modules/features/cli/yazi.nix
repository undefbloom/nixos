{ ... }:
let
  common = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [ yazi ];
  };
in
{
  flake.nixosModules.yazi = common;
  flake.darwinModules.yazi = common;
}
