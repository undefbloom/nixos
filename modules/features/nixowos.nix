{ inputs, ... }: {
  flake.nixosModules.nixowos = { ... }: {
    imports = [ inputs.nixowos.nixosModules.default ];
    nixowos.enable = true;
  };
}
