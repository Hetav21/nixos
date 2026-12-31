{
  features.binfmt.nixos = {
    config,
    lib,
    ...
  }: {
    # --- Emulated Systems ---
    boot.binfmt.emulatedSystems = lib.mkIf (!(config.wsl.enable or false)) [
      "aarch64-linux"
      "riscv64-linux"
    ];
  };
}
