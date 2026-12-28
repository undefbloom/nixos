{ self, ... }:
let
  names = [
    "core"
    "fonts"
    "cli"
    "dev"
    "games"
    "gui-core"
    "gui-comms"
    "gui-music"
    "obsidian"
  ];
  mkShared = modules: { imports = map (n: modules.${n}) names; };
in
{
  flake.nixosModules.system-personal-shared = mkShared self.nixosModules;
  flake.darwinModules.system-personal-shared = mkShared self.darwinModules;
}
