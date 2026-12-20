{
  self,
  inputs,
  ...
}:
let
  common =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      programs.gnupg.agent.enable = true;

      sops.secrets.gpg-signing-key = {
        sopsFile = ../../secrets/git.yaml;
        owner = config.my.user.name;
      };
    };
in
{
  perSystem =
    {
      pkgs,
      lib,
      self',
      ...
    }:
    {
      packages.git = inputs.wrappers.wrappers.git.wrap {
        inherit pkgs;
        settings = {
          user = {
            email = "lea@anhalt.me";
            name = "Lea Anhalt";
            signingkey = "2D096CBBD80E9D00";
          };
          commit.gpgsign = true;
          tag.gpgsign = true;
          gpg.program = "${pkgs.gnupg}/bin/gpg";
          credential.helper = if pkgs.stdenv.hostPlatform.isDarwin then "osxkeychain" else "store";
		  fetch.prune = true;
		  push.autoSetupRemote = true;
        };
      };
    };

  flake.nixosModules.git = { config, pkgs, ... }: {
    imports = [ common ];

    programs.git = {
      enable = true;
      package = self.packages.${pkgs.stdenv.hostPlatform.system}.git;
    };

    programs.gnupg.agent.pinentryPackage = pkgs.pinentry-all;

    systemd.user.services.gpg-import-signing-key = {
      description = "Import git signing key";
      wantedBy = [ "default.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        ${pkgs.gnupg}/bin/gpg --batch --quiet --import ${config.sops.secrets.gpg-signing-key.path}
      '';
    };
  };

  flake.darwinModules.git =
    { config, pkgs, ... }:
    let
      user = config.my.user.name;
      conf = pkgs.writeText "gpg-agent.conf" ''
        pinentry-program ${pkgs.pinentry_mac}/bin/pinentry-mac
      '';
    in
    {
      imports = [ common ];
      environment.systemPackages = with pkgs; [
        self.packages.${pkgs.stdenv.hostPlatform.system}.git
        pinentry_mac
      ];

      launchd.user.agents.gpg-import-signing-key = {
        serviceConfig = {
          ProgramArguments = [
            "${pkgs.gnupg}/bin/gpg"
            "--batch"
            "--quiet"
            "--import"
            config.sops.secrets.gpg-signing-key.path
          ];
          RunAtLoad = true;
        };
      };

      system.activationScripts.postActivation.text = ''
        home=/Users/${user}
        mkdir -p "$home/.gnupg"
        chmod 700 "$home/.gnupg"
        install -m 600 ${conf} "$home/.gnupg/gpg-agent.conf"
        chown -R ${user} "$home/.gnupg"
        sudo -u ${user} ${pkgs.gnupg}/bin/gpgconf --kill gpg-agent || true
      '';
    };
}
