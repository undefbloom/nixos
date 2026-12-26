{
  flake.nixosModules.direnv = {
    programs.direnv = {
      enable = true;
      silent = true;
    };
  };

  flake.darwinModules.direnv = {
    programs.direnv = {
      enable = true;
      silent = true;
    };
  };
}
