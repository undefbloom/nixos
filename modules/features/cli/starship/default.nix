{ moduleWithSystem, inputs, ... }:
let
  common = moduleWithSystem (
    { self', ... }:
    { pkgs, ... }:
    let
      starship = "${self'.packages.starship}/bin/starship";
    in
    {
      environment.systemPackages = [ self'.packages.starship ];
      programs.zsh.interactiveShellInit = ''
        eval "$(${starship} init zsh --print-full-init \
          | ${pkgs.gnused}/bin/sed "s|/nix/store/[^ '\"]*/bin/starship|${starship}|g")"
      '';
    }
  );
in
{
  perSystem = { pkgs, lib, ... }: {
    packages.starship = inputs.wrappers.wrappers.starship.wrap {
      inherit pkgs;
      settings = lib.importTOML ./starship.toml;
    };
  };

  flake.nixosModules.starship = common;
  flake.darwinModules.starship = common;
}
