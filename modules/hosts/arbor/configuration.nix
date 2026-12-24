{ ... }:
let
  greenhouse = "100.92.252.12";
in
{
  flake.nixosModules.arborConfiguration = { pkgs, config, ... }: {
    imports = [ ./_hardware-configuration.nix ];

    networking.hostName = "arbor";
    my.domain = "undefbloom.com";

    # Configure Caddy
    my.caddy.acmeEmail = "lea@anhalt.me";

    my.caddy-portal.proxies = {
      firefly = "greenhouse:80";
      owl = "greenhouse:80";
      magpie = "greenhouse:80";
      snail = "greenhouse:80";
      weaver = "greenhouse:80";
    };

    my.caddy-portal.onDemand = {
      ask = "https://snail.undefbloom.com/.well-known/caddy/ask";
      proxies = {
        "*.snail" = "greenhouse:80";
      };
    };

    my.caddy-portal.tempRedirects = {
      "${config.my.domain}" = "https://lnk.bio/undefbloom";
      "www.${config.my.domain}" = "https://lnk.bio/undefbloom";

      # Legacy redirects
      "bittim.dev" = "https://linktr.ee/bittim";
      "www.bittim.dev" = "https://linktr.ee/bittim";
    };

    # Configure forwards
    my.portal-forward.forwards.minecraft = {
      port = 25565;
      to = "${greenhouse}:25565";
    };

    my.portal-forward.forwards.factorio = {
      port = 34197;
      to = "${greenhouse}:34197";
    };
  };
}
