{
  extraLib,
  lib,
  pkgs,
  ...
} @ args:
extraLib.modules.mkModule args {
  name = "home.desktop.hypridle";
  hasCli = false;
  hasGui = true;

  guiConfig = let
    hyprctl = lib.getExe' pkgs.hyprland "hyprctl";
    loginctl = lib.getExe' pkgs.systemd "loginctl";
    hyprlock = lib.getExe pkgs.hyprlock;
  in {
    # --- Hypridle Daemon Configuration ---
    services.hypridle = {
      enable = true;
      settings = {
        general = {
          lock_cmd = "pidof hyprlock || ${hyprlock}";
          before_sleep_cmd = "${loginctl} lock-session";
          after_sleep_cmd = "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
          ignore_dbus_inhibit = false;
          ignore_wayland_inhibit = false;
        };

        listener = [
          {
            timeout = 600;
            on-timeout = "${loginctl} lock-session";
          }
          {
            timeout = 660;
            on-timeout = "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"disable\" })'";
            on-resume = "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
          }
        ];
      };
    };
  };
}
