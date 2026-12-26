let
  starshipConfig = ./starship.toml;
in
{
  flake.nixosModules.starship = {
    programs.starship.enable = true;
    environment.variables.STARSHIP_CONFIG = "${starshipConfig}";
  };

  flake.darwinModules.starship = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.starship ];
    environment.variables.STARSHIP_CONFIG = "${starshipConfig}";
    programs.zsh = {
      enable = true;
      interactiveShellInit = ''
        eval "$(${pkgs.starship}/bin/starship init zsh)"
      '';
    };
  };
}
