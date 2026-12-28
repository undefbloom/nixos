{ self, ... }:
let
  shared = [
    "ghostty"
    "vscode"
  ];
  nixosOnly = [ "zen-browser" ];
  darwinOnly = [ ];

  mkGuiCore = modules: extra: {
    imports = map (n: modules.${n}) (shared ++ extra);
  };
in
{
  flake.nixosModules.gui-core = mkGuiCore self.nixosModules nixosOnly;
  flake.darwinModules.gui-core = mkGuiCore self.darwinModules darwinOnly;
}
