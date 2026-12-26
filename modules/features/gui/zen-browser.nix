{ inputs, ... }:
let
  common = { pkgs, ... }: {
    environment.systemPackages = [
      inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default
    ];
  };
in
{
  flake.nixosModules.zen-browser = common;
  flake.darwinModules.zen-browser = common;
}
