{ moduleWithSystem, ... }:
{
  perSystem = { inputs', ... }: {
    packages.nvim = inputs'.nvim.packages.default;
  };

  flake.nixosModules.nvim = moduleWithSystem (
    { self', ... }: {
      programs.neovim = {
        enable = true;
        package = self'.packages.nvim;
      };
    }
  );

  flake.darwinModules.nvim = moduleWithSystem (
    { self', ... }: {
      environment.systemPackages = [ self'.packages.nvim ];
    }
  );
}
