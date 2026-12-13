{ ... }: {
  flake.nixosModules.ollama = { pkgs, ... }: {
    services.ollama = {
      enable = true;
      package = pkgs.ollama-vulkan;
      environmentVariables = {
        OLLAMA_IGPU_ENABLE = "1";
      };
    };

    my.proxy.beetle.port = 11434;
  };
}
