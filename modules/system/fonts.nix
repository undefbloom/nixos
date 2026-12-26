{ ... }:
let
  common = { pkgs, ... }: {
    fonts.packages = [ pkgs.maple-mono.NF ];
  };
in
{
  flake.nixosModules.fonts = common;
  flake.darwinModules.fonts = common;
}
