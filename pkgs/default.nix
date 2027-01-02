{pkgs, ...}: {
  # --- Standalone Tools ---
  gitignore = pkgs.callPackage ./gitignore {};
  agent-desktop-windows = pkgs.callPackage ./agent-desktop-windows {};

  # --- Agent & AI Resources ---
  agent-sources = pkgs.callPackage ./agent-sources {};
}
