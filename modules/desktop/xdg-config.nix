{
  profiles.desktop.nixos = {pkgs, ...}: let
    browser = "helium";
  in {
    # --- Session Variables ---
    environment.sessionVariables = {
      XDG_CONFIG_HOME = "$HOME/.config";
      XDG_DATA_HOME = "$HOME/.local/share";
      XDG_STATE_HOME = "$HOME/.local/state";
      XDG_CACHE_HOME = "$HOME/.cache";
      XDG_SCREENSHOTS_DIR = "$HOME/Pictures/screenshots";
      XDG_SESSION_TYPE = "wayland";
      XDG_CURRENT_DESKTOP = "Hyprland";
      XDG_SESSION_DESKTOP = "Hyprland";
    };

    # --- XDG User & MIME Configuration ---
    xdg = {
      autostart.enable = true;
      mime.defaultApplications = {
        # Web & HTML
        "x-scheme-handler/http" = "${browser}.desktop";
        "x-scheme-handler/https" = "${browser}.desktop";
        "x-scheme-handler/chrome" = "${browser}.desktop";
        "text/html" = "${browser}.desktop";
        "application/x-extension-htm" = "${browser}.desktop";
        "application/x-extension-html" = "${browser}.desktop";
        "application/x-extension-shtml" = "${browser}.desktop";
        "application/x-extension-xhtml" = "${browser}.desktop";
        "application/xhtml+xml" = "${browser}.desktop";
        "application/x-extension-xht" = "${browser}.desktop";
        "x-scheme-handler/about" = "${browser}.desktop";
        "x-scheme-handler/unknown" = "${browser}.desktop";

        # File Management
        "inode/directory" = "thunar.desktop";

        # Text Editors
        "text/plain" = "dev.zed.Zed.desktop";
        "text/markdown" = "obsidian.desktop";
        "application/x-zerosize" = "dev.zed.Zed.desktop";
        "application/x-ipynb+json" = "code.desktop";

        # Terminal
        "x-scheme-handler/terminal" = "ghostty.desktop";

        # Media & Documents
        "video/quicktime" = "mpv.desktop";
        "video/x-matroska" = "mpv.desktop";
        "image/png" = "org.gnome.Papers.desktop";
        "image/jpeg" = "org.gnome.Papers.desktop";

        # Office Formats
        "application/vnd.oasis.opendocument.text" = "org.libreoffice.LibreOffice.writer.desktop";
        "application/vnd.oasis.opendocument.spreadsheet" = "org.libreoffice.LibreOffice.calc.desktop";
        "application/vnd.oasis.opendocument.presentation" = "org.libreoffice.LibreOffice.impress.desktop";
        "application/vnd.ms-excel" = "org.libreoffice.LibreOffice.calc.desktop";
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = "org.libreoffice.LibreOffice.calc.desktop";
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = "org.libreoffice.LibreOffice.writer.desktop";
        "application/msword" = "org.libreoffice.LibreOffice.writer.desktop";
        "application/vnd.ms-powerpoint" = "org.libreoffice.LibreOffice.impress.desktop";
        "application/vnd.openxmlformats-officedocument.presentationml.presentation" = "org.libreoffice.LibreOffice.impress.desktop";

        # PDF & Torrents
        "application/pdf" = "microsoft-edge.desktop";
        "application/x-bittorrent" = "org.qbittorrent.qBittorrent.desktop";
        "x-scheme-handler/magnet" = "org.qbittorrent.qBittorrent.desktop";

        # URL Handlers
        "x-scheme-handler/discord" = "vesktop.desktop";
        "x-scheme-handler/bruno" = "bruno.desktop";
        "bruno" = "bruno.desktop";
        "x-scheme-handler/tonsite" = "org.telegram.desktop.desktop";
      };

      # --- Portals ---
      portal = {
        enable = true;
        wlr.enable = false;
        xdgOpenUsePortal = true;
        extraPortals = [
          pkgs.xdg-desktop-portal-hyprland
          pkgs.xdg-desktop-portal-gtk
        ];
        config.common.default = ["hyprland"];
      };
      menus.enable = true;
      icons.enable = true;
      sounds.enable = true;
    };

    # --- XServer Keyboard Configuration ---
    services.xserver = {
      enable = true;
      exportConfiguration = true;
      xkb = {
        layout = "us";
        variant = "";
      };
      videoDrivers = ["modesetting"];
    };
  };
}
