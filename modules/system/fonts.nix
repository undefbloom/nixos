{ ... }:
let
  common = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [ maple-mono.NF ];
  };
in
{
  flake.nixosModules.fonts = common;
  flake.darwinModules.fonts = common;
}
