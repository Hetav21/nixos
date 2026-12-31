{
  profiles.desktop.nixos = {
    # --- Stremio Flatpak ---
    services.flatpak.packages = [
      "com.stremio.Stremio"
    ];
  };
}
