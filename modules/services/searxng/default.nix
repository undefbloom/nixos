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
    };

    my.proxy.spider.port = 8888;
  };
}
