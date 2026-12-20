{ self, ... }:
let
  names = [
    "zsh"
    "nvim"
    "git"
    "hyfetch"
    "starship"
  ];
  mkCli = modules: { imports = map (n: modules.${n}) names; };
in
{
  flake.nixosModules.cli = mkCli self.nixosModules;
  flake.darwinModules.cli = mkCli self.darwinModules;
}
