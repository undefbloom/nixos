{ ... }:
let
  common = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      discord
    ];
  };
in
{
  flake.nixosModules.discord = common;
  flake.darwinModules.discord = common;
}
