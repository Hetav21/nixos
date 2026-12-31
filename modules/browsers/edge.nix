{
  profiles.desktop.nixos = {
    # --- Microsoft Edge Flatpak ---
    services.flatpak.packages = [
      "com.microsoft.Edge"
    ];
  };
}
