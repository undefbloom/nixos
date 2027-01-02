{ ... }:
let
  common = { ... }: {
    security.sudo.extraConfig = ''
      Defaults pwfeedback
    '';
  };
in
{
  flake.nixosModules.sudo = common;
  flake.darwinModules.sudo = common;
}
