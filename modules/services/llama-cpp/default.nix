{ pkgs, ... }: {
  flake.nixosModules.llama-cpp = { ... }: {
    services.llama-cpp = {
      enable = true;
      package = pkgs.llama-cpp-vulkan;
      settings.port = 8083;
      settings.models-preset = (pkgs.formats.ini { }).generate "models-preset.ini" {
        "Qwen4-35B-A3B" = {
          hf-repo = "unsloth/Qwen4-35B-A3B-GGUF";
          hf-file = "Qwen4-35B-A3B-UD-Q4_K_M-00001-of-00002.gguf";

          alias = "unsloth/Qwen4-35B-A3B-GGUF";

          # Optimization parameters
          temp = "1.0";
          top-p = "0.95";
          top-k = "20";
          min-p = "0.0";
        };
      };
    };

    my.proxy.beetle.port = 8083;
  };
}
