{ self, ... }:
let
  shared = [
    "prism-launcher"
    "steam"
  ];
  nixosOnly = [ "umu-launcher" ];
  darwinOnly = [ ];

  mkGames = modules: extra: {
    imports = map (n: modules.${n}) (shared ++ extra);
  };
in
{
  flake.nixosModules.games = mkGames self.nixosModules nixosOnly;
  flake.darwinModules.games = mkGames self.darwinModules darwinOnly;
}
