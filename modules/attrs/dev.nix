{ self, ... }:
let
  names = [
    "direnv"
    "lazygit"
  ];
  mkCli = modules: {
    imports = map (n: modules.${n}) names;
    my.git.sign = true;
  };
in
{
  flake.nixosModules.dev = mkCli self.nixosModules;
  flake.darwinModules.dev = mkCli self.darwinModules;
}
