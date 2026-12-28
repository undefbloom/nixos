{ self, ... }:
let
  shared = [
    "discord"
  ];
  nixosOnly = [ ];
  darwinOnly = [ ];

  mkGuiComms = modules: extra: {
    imports = map (n: modules.${n}) (shared ++ extra);
  };
in
{
  flake.nixosModules.gui-comms = mkGuiComms self.nixosModules nixosOnly;
  flake.darwinModules.gui-comms = mkGuiComms self.darwinModules darwinOnly;
}
