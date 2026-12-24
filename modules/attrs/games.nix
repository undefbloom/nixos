{ self, ... }:
let
  names = [
    "prism-launcher"
  ];
  mkGames = modules: { imports = map (n: modules.${n}) names; };
in
{
  flake.nixosModules.games = mkGames self.nixosModules;
  flake.darwinModules.games = mkGames self.darwinModules;
}
