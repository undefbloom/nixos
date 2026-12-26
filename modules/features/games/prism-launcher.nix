{ ... }:
let
  common = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [ prismlauncher ];
  };
in
{
  flake.nixosModules.prism-launcher = common;
  flake.darwinModules.prism-launcher = common;
}
