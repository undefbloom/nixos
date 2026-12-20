{ self, ... }:
let
  names = [
    "direnv"
    "lazygit"
  ];
  mkCli = modules: { imports = map (n: modules.${n}) names; };
in
{
  flake.nixosModules.dev = mkCli self.nixosModules;
  flake.darwinModules.dev = mkCli self.darwinModules;
}
