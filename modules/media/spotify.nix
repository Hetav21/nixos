{
  profiles.desktop.nixos = {
    # --- Spotify Flatpak ---
    services.flatpak.packages = [
      "com.spotify.Client"
    ];
  };
}
