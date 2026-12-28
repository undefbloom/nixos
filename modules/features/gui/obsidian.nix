{ ... }:
let
  common = { pkgs, ... }: { environment.systemPackages = with pkgs; [ obsidian ]; };
in
{
  flake.nixosModules.obsidian = common;
  flake.darwinModules.obsidian = common;
}
