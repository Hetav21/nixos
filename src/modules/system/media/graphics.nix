{extraLib, ...} @ args:
extraLib.modules.mkModule args {
  name = "system.media.graphics";
  hasCli = false;
  hasGui = true;
  guiConfig = {
    # --- Image Viewer Flatpak ---
    services.flatpak.packages = [
      "org.gnome.Loupe"
    ];
  };
}
