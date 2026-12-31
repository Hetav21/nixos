{
  profiles.desktop.home = {pkgs, ...}: {
    # --- Packages ---
    home.packages = [
      pkgs.waypaper
    ];

    # --- Wallpaper Daemon ---
    services.awww = {
      enable = true;
      package = pkgs.awww;
    };
  };
}
