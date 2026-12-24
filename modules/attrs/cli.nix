{ self, ... }:
let
  names = [
    "zsh"
    "nvim"
    "git"
    "hyfetch"
    "starship"
    "ripgrep"
  ];
  mkCli = modules: { imports = map (n: modules.${n}) names; };
in
{
  flake.nixosModules.cli = mkCli self.nixosModules;
  flake.darwinModules.cli = mkCli self.darwinModules;
}
