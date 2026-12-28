{
  extraLib,
  pkgs,
  config,
  ...
} @ args:
extraLib.modules.mkModule args {
  name = "home.desktop.launcher";
  hasCli = false;
  hasGui = true;

  guiConfig = {
    # --- Hyprland Keybindings ---
    wayland.windowManager.hyprland.extraConfig = ''
      hl.bind("SUPER + D", hl.dsp.exec_cmd("vicinae toggle"))
      hl.bind("SUPER + V", hl.dsp.exec_cmd("vicinae vicinae://launch/clipboard/history"))
      hl.bind("SUPER + Space", hl.dsp.exec_cmd("vicinae vicinae://launch/core/search-emojis"))
      hl.bind("SUPER + Q", hl.dsp.exec_cmd("vicinae vicinae://launch/calculator/history"))
    '';

    # --- Vicinae Application Launcher ---
    programs.vicinae = {
      enable = true;
      package = pkgs.vicinae;

      systemd = {
        enable = true;
        autoStart = true;
        target = "hyprland-session.target";
      };

      settings = {
        close_on_focus_loss = true;
        consider_preedit = true;
        pop_to_root_on_close = true;
        favicon_service = "twenty";
        search_files_in_root = true;

        font = {
          normal = config.stylix.fonts.serif;
          size = config.stylix.fonts.sizes.popups;
        };

        launcher_window = {
          layer_shell.enabled = true;
          opacity = config.stylix.opacity.popups;
        };
      };

      extensions = with pkgs.vicinaeExtensions; [
        nix
        wifi-commander
        pulseaudio
        player-pilot
        port-killer
        helium
        hypr
      ];
    };
  };
}
