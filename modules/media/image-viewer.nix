{
  profiles.desktop.nixos = {
    # --- Image Viewer Flatpak ---
    services.flatpak.packages = [
      "org.gnome.Loupe"
    ];
  };
}
