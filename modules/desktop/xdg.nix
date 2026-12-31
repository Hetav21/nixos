{
  profiles.desktop.nixos = {
    # --- Base Directories ---
    environment.sessionVariables = {
      XDG_CONFIG_HOME = "$HOME/.config";
      XDG_DATA_HOME = "$HOME/.local/share";
      XDG_STATE_HOME = "$HOME/.local/state";
      XDG_CACHE_HOME = "$HOME/.cache";
      XDG_SCREENSHOTS_DIR = "$HOME/Pictures/screenshots";
    };

    # --- Desktop Integration ---
    xdg = {
      autostart.enable = true;
      menus.enable = true;
      icons.enable = true;
      sounds.enable = true;
    };
  };
}
