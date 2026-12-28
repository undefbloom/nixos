{ ... }:
let
  common = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      discord
      concord-tui
    ];
  };
in
{
  flake.nixosModules.discord = common;
  flake.darwinModules.discord = common;
}
