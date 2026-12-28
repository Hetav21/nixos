{pkgs, ...}: {
  # --- Standalone Tools ---
  gitignore = pkgs.callPackage ./gitignore {};
  antigravity-wsl-shim = pkgs.callPackage ./antigravity-wsl-shim {};
  agent-desktop-windows = pkgs.callPackage ./agent-desktop-windows {};

  # --- Agent & AI Resources ---
  agent-sources = pkgs.callPackage ./agent-sources {};
}
