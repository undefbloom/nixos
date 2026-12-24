{ self, ... }:
let
  names = [
    "core"
    "cli"
    "dev"
    "games"
    "fonts"
    "ghostty"
  ];
  mkShared = modules: { imports = map (n: modules.${n}) names; };
in
{
  flake.nixosModules.system-personal-shared = mkShared self.nixosModules;
  flake.darwinModules.system-personal-shared = mkShared self.darwinModules;
}
