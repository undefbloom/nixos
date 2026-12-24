{ moduleWithSystem, inputs, ... }: {
  perSystem = { pkgs, ... }: {
    packages.starship = inputs.wrappers.wrappers.starship.wrap {
      inherit pkgs;
      preset = [ "pastel-powerline" ];
    };
  };

  flake.nixosModules.starship = moduleWithSystem (
    { self', ... }: {
      programs.starship = {
        enable = true;
        package = self'.packages.starship;
      };
    }
  );

  flake.darwinModules.starship = moduleWithSystem (
    { self', ... }: {
      environment.systemPackages = [ self'.packages.starship ];
    }
  );
}
