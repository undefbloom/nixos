{ self, ... }:
let
  greenhouse = "100.92.252.12";
in
{
  flake.nixosModules.arborConfiguration = { pkgs, config, ... }: {
    imports = [ ./_hardware-configuration.nix ];

    networking.hostName = "arbor";
    my.domain = "undefbloom.com";

    # Setup SOPS to point to the actual file
    sops.defaultSopsFile = "${self}/secrets/arbor.yaml";

    # Configure Caddy
    my.caddy.acmeEmail = "lea@anhalt.me";

    my.caddy-edge.proxies = {
      pollen = "greenhouse:80";
      firefly = "greenhouse:80";
      owl = "greenhouse:80";
      magpie = "greenhouse:80";
      snail = "greenhouse:80";
      weaver = "greenhouse:80";
      silkworm = "greenhouse:80";
      dormouse = "greenhouse:80";
      cuckoo = "greenhouse:80";
      cricket = "greenhouse:80";
      spirit = "greenhouse:80";
      mole = "greenhouse:80";
    };

    services.caddy.virtualHosts."mole.undefbloom.com".extraConfig = ''
      respond /api/collections/_superusers/* 403
      respond /api/collections/pbc_3142635823/* 403
    '';

    my.caddy-edge.onDemand = {
      ask = "https://snail.undefbloom.com/.well-known/caddy/ask";
      proxies = {
        "*.snail" = "greenhouse:80";
      };
    };

    my.caddy-edge.tempRedirects = {
      "${config.my.domain}" = "https://lnk.bio/undefbloom";
      "www.${config.my.domain}" = "https://lnk.bio/undefbloom";

      # Legacy redirects
      "bittim.dev" = "https://linktr.ee/bittim";
      "www.bittim.dev" = "https://linktr.ee/bittim";
    };

    # Configure forwards
    my.edge-forward.forwards.minecraft = {
      port = 25565;
      to = "${greenhouse}:25565";
    };

    my.edge-forward.forwards.factorio = {
      proto = [ "udp" ];
      port = 34197;
      to = "${greenhouse}:34197";
    };

    # Configure backups
    my.backup.stopServices = [
      "gatus"
      "headscale"
      "headplane"
    ];
  };
}
