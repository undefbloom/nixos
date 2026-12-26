{ self, ... }:
let
  shared = [ "ghostty" ];
  nixosOnly = [ "zen-browser" ];
  darwinOnly = [ ];

  mkGames = modules: extra: {
    imports = map (n: modules.${n}) (shared ++ extra);
  };
in
{
  flake.nixosModules.gui-core = mkGames self.nixosModules nixosOnly;
  flake.darwinModules.gui-core = mkGames self.darwinModules darwinOnly;
}
