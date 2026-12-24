{ ... }: {
  flake.nixosModules.arborConfiguration = { pkgs, config, ... }: {
    imports = [ ./_hardware-configuration.nix ];

    networking.hostName = "arbor";
    my.domain = "undefbloom.com";

    # Configure Caddy
    my.caddy.acmeEmail = "lea@anhalt.me";

    my.caddy-portal.proxies = {
      firefly = "greenhouse:80";
      owl = "greenhouse:80";
      bee = "greenhouse:80";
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

    # Fix headers for some requests (TEMP)
    services.caddy.virtualHosts."snail.undefbloom.com".extraConfig = ''
      @noAppView {
        path /xrpc/app.bsky.*
        not path /xrpc/app.bsky.actor.getPreferences /xrpc/app.bsky.actor.putPreferences
        not header Atproto-Proxy *
      }
      request_header @noAppView Atproto-Proxy did:web:api.bsky.app#bsky_appview
    '';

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
      to = "100.92.151.69:25565";
    };
  };
}
