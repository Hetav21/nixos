{
  features.ollama.nixos = {
    config,
    lib,
    pkgs,
    ...
  }: let
    isNvidiaEnabled = lib.elem "nvidia" config.services.xserver.videoDrivers;
    isAmdgpuEnabled = lib.elem "amdgpu" config.services.xserver.videoDrivers;
  in {
    # --- Ollama Service ---
    services.ollama = {
      enable = true;
      environmentVariables = {
        OLLAMA_ORIGINS = "chrome-extension://*,moz-extension://*,safari-web-extension://*";
      };
      package =
        if isNvidiaEnabled
        then pkgs.ollama-cuda
        else if isAmdgpuEnabled
        then pkgs.ollama-rocm
        else pkgs.ollama;
      acceleration =
        if isNvidiaEnabled
        then "cuda"
        else if isAmdgpuEnabled
        then "rocm"
        else null;
    };
  };
}
