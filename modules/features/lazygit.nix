{ ... }:
let
  common = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [ lazygit ];
  };
in
{
  flake.nixosModules.lazygit = common;
  flake.darwinModules.lazygit = common;
}
