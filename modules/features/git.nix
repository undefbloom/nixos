{
  self,
  inputs,
  ...
}:
let
  options = { lib, ... }: {
    options.my.git.sign = lib.mkEnableOption "SSH commit signing";
  };

  gitFor =
    config: pkgs:
    self.packages.${pkgs.stdenv.hostPlatform.system}.${
      if config.my.git.sign then "git-signing" else "git"
    };
in
{
  perSystem =
    { pkgs, ... }:
    let
      name = "Lea Anhalt";
      email = "lea@anhalt.me";
      keys = [
        # Orchid (MacBook)
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPgs7XcyM955HeXFHc87jCGzhZbuxsZpxg0QsIWDaoqm Orchid"

        # Dahlia (Windows)
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAII/phV2FxL1+joEwPGphAjbdEYBW1P8SVMMG/SLA0Miw Dahlia"
      ];
      allowedSigners = pkgs.writeText "allowed_signers" (
        pkgs.lib.concatMapStrings (k: "${email} ${k}\n") keys
      );

      base = {
        user = { inherit name email; };
        fetch.prune = true;
        push.autoSetupRemote = true;
        init.defaultBranch = "main";
      };

      signing = {
        gpg.format = "ssh";
        gpg.ssh.allowedSignersFile = "${allowedSigners}";
        user.signingkey = "~/.ssh/id_ed25519.pub";
        commit.gpgsign = true;
        tag.gpgsign = true;
      };

      mkGit = settings: inputs.wrappers.wrappers.git.wrap { inherit pkgs settings; };
    in
    {
      packages.git = mkGit base;
      packages.git-signing = mkGit (pkgs.lib.recursiveUpdate base signing);
    };

  flake.nixosModules.git = { config, pkgs, ... }: {
    imports = [ options ];
    programs.git = {
      enable = true;
      package = gitFor config pkgs;
    };
  };

  flake.darwinModules.git = { config, pkgs, ... }: {
    imports = [ options ];
    environment.systemPackages = [ (gitFor config pkgs) ];
  };
}
