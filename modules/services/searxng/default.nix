{ ... }: {
  flake.nixosModules.searxng = { config, ... }: {
    sops.secrets.searxng-secret = { };

    sops.templates."searx.env".content = ''
      SEARX_SECRET_KEY=${config.sops.placeholder.searxng-secret}
    '';

    services.searx = {
      enable = true;
      redisCreateLocally = true;
      environmentFile = config.sops.templates."searx.env".path;
      settings = {
        server = {
          bind_address = "0.0.0.0";
          port = 8888;
          secret_key = "@SEARX_SECRET_KEY@";
        };

        search.formats = [
          "html"
          "json"
        ];

        server.limiter = false;
      };
    };

    my.proxy.spider.port = 8888;
  };
}
