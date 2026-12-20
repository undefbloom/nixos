{ ... }: {
  flake.nixosModules.open-webui = { ... }: {
    services.open-webui = {
      enable = true;
      port = 11111;
    };

    my.proxy.cricket.port = 11111;
  };
}
