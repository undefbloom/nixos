{ self, ... }:
let
  shared = [
    "direnv"
    "lazygit"
  ];
  nixosOnly = [ ];
  darwinOnly = [ ];

  mkCli = modules: extra: {
    imports = map (n: modules.${n}) (shared ++ extra);
    my.git.sign = true;
  };
in
{
  flake.nixosModules.dev = mkCli self.nixosModules nixosOnly;
  flake.darwinModules.dev = mkCli self.darwinModules darwinOnly;
}
