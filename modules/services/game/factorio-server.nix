{ self, lib, ... }: {
  flake.nixosModules.factorio-server = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.factorio-headless ];
    nixpkgs.config.allowUnfreePredicate =
      pkg:
      builtins.elem (lib.getName pkg) [
        "factorio-headless"
      ];

    services.factorio = {
      enable = true;
      openFirewall = true;
      admins = [ "undefbloom" ];
      description = "My private Factorio server";
      game-name = "Bloom Factory";
      allowedPlayers = [ "undefbloom" ];
      autosave-interval = 10;

      extraSettings = {
        max_players = 1;
      };

      mods =
        let
          modDir = "${self}/res/factorio/mods/";
          modList = lib.pipe modDir [
            builtins.readDir
            (lib.filterAttrs (k: v: v == "regular"))
            (lib.mapAttrsToList (k: v: k))
            (builtins.filter (lib.hasSuffix ".zip"))
          ];
          validPath =
            modFileName:
            builtins.path {
              path = modDir + "/${modFileName}";
              name = lib.strings.sanitizeDerivationName modFileName;
            };
          modToDrv =
            modFileName:
            pkgs.runCommand "copy-factorio-mods" { } ''
              mkdir $out
              ln -s '${validPath modFileName}' $out/'${modFileName}'
            ''
            // {
              deps = [ ];
            };
        in
        builtins.map modToDrv modList;
    };
  };
}
