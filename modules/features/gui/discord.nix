{ ... }:
let
  common = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      discord
      discordo
    ];
  };
in
{
  flake.nixosModules.discord = common;
  flake.darwinModules.discord = common;
}
