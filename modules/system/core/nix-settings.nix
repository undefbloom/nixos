{ inputs, ... }:
let
  common = { lib, pkgs, ... }: {
    nix = {
      settings.experimental-features = lib.mkDefault [
        "nix-command"
        "flakes"
      ];
      nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
      optimise.automatic = true;
      gc = {
        automatic = true;
        options = "--delete-older-than 5d";
      };
    };
    nixpkgs.config.allowUnfree = true;

    environment.systemPackages = with pkgs; [ nixfmt ];
  };
in
{
  perSystem = { system, ... }: {
    _module.args = {
      unfreePkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    };
  };

  flake.nixosModules.nix = {
    imports = [ common ];
    nix.gc.dates = "daily";
  };

  flake.darwinModules.nix = {
    imports = [ common ];
    nix.gc.interval = {
      Hour = 3;
      Minute = 15;
    }; # daily at 03:15
  };
}
