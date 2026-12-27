{
  extraLib,
  lib,
  pkgs,
  ...
} @ args:
extraLib.modules.mkModule args {
  name = "home.desktop.hyprshot";
  hasCli = false;
  hasGui = true;

  guiConfig = {
    # --- Hyprland Screenshot Keybindings ---
    wayland.windowManager.hyprland.extraConfig = ''
      hl.bind("CTRL + print", hl.dsp.exec_cmd("${lib.getExe pkgs.hyprshot} -m output -o ~/Pictures/Screenshots"))
      hl.bind("CTRL + SHIFT + print", hl.dsp.exec_cmd("${lib.getExe pkgs.hyprshot} -m region -o ~/Pictures/Screenshots"))
      hl.bind("SUPER + SHIFT + D", hl.dsp.exec_cmd("${lib.getExe pkgs.hyprshot} -m region --clipboard-only"))
    '';
  };
}
