{ moduleWithSystem, ... }:
let
  common = { ... }: {
    environment.variables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };
in
{
  perSystem = { inputs', ... }: {
    packages.nvim = inputs'.nvim.packages.default;
  };

  flake.nixosModules.nvim = moduleWithSystem (
    { self', ... }: {
      imports = [ common ];
      programs.neovim = {
        enable = true;
        package = self'.packages.nvim;
      };
    }
  );

  flake.darwinModules.nvim = moduleWithSystem (
    { self', ... }: {
      imports = [ common ];
      environment.systemPackages = [ self'.packages.nvim ];
    }
  );
}
