{ ... }: {
  flake.nixosModules.ollama = { pkgs, ... }: {
    services.ollama = {
      enable = true;
      package = pkgs.ollama;
      environmentVariables = {
        OLLAMA_CONTEXT_LENGTH = "8192";
        OLLAMA_MAX_LOADED_MODELS = "2";
      };
    };

    my.proxy.beetle.port = 11434;
  };
}
