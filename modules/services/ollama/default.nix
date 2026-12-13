{ ... }: {
  flake.nixosModules.ollama = { pkgs, ... }: {
    services.ollama = {
      enable = true;
      package = pkgs.ollama-vulkan;
    };

    my.proxy.beetle.port = 11434;
  };
}
