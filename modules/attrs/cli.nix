{ self, ... }:
let
  shared = [
    "zsh"
    "nvim"
    "git"
    "hyfetch"
    "starship"
    "ripgrep"
    "yazi"
  ];
  nixosOnly = [ "nixowos" ];
  darwinOnly = [ ];

  mkCli = modules: extra: {
    imports = map (n: modules.${n}) (shared ++ extra);
  };
in
{
  flake.nixosModules.cli = mkCli self.nixosModules nixosOnly;
  flake.darwinModules.cli = mkCli self.darwinModules darwinOnly;
}
