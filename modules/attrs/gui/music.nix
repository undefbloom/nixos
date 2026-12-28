{ self, ... }:
let
  shared = [ ];
  nixosOnly = [ "cider" ];
  darwinOnly = [ "ableton-live" ];

  mkGuiMusic = modules: extra: {
    imports = map (n: modules.${n}) (shared ++ extra);
  };
in
{
  flake.nixosModules.gui-music = mkGuiMusic self.nixosModules nixosOnly;
  flake.darwinModules.gui-music = mkGuiMusic self.darwinModules darwinOnly;
}
