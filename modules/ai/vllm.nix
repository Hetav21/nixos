{
  features.vllm.nixos = {pkgs, ...}: {
    # --- vLLM ---
    environment.systemPackages = [
      pkgs.vllm
    ];
  };
}
