{
  profiles.desktop.home = {pkgs, ...}: {
    # --- Hyprpaper Wallpaper Daemon ---
    services.hyprpaper = {
      enable = true;
      package = pkgs.hyprpaper;
      settings = {
        ipc = true;
        splash = false;
      };
    };
  };
}
