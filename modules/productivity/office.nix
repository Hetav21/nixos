{
  profiles.desktop.nixos = {
    # --- Flatpak Applications ---
    services.flatpak.packages = [
      "org.libreoffice.LibreOffice"
      "org.onlyoffice.desktopeditors"
    ];
  };
}
