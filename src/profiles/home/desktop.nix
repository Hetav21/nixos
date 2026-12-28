{
  extraLib,
  pkgs,
  ...
} @ args:
extraLib.modules.mkProfileModule args {
  name = "profiles.home.desktop";
  description = "Consolidated desktop home profile";

  profileConfig = {
    # --- System Settings & Utilities ---
    home.system = {
      packages.enable = true;
      # downloads.enable = true; # CLI download tools
      settings.enable = true;
    };

    # --- Development Tools ---
    home.development = {
      git.enable = true;
      neovim.enable = true;
      ssh.enable = true;
      agents.enable = true;
      misc.enable = true;
      misc.enableGui = true;
      editors.enableGui = true;
    };

    # --- Shell & CLI Tools ---
    home.shell = {
      shells.enable = true;
      tmux.enable = true;
      tools.enable = true;
      newsboat.enable = true;
      terminals.enableGui = true;
    };

    # --- Desktop Components ---
    home.desktop = {
      hyprland.enableGui = true;
      hypridle.enableGui = true;
      hyprlock.enableGui = true;
      hyprpaper.enableGui = true;
      hyprshot.enableGui = true;
      clipboard.enableGui = true;
      launcher.enableGui = true;
      notification.enableGui = true;
      wallpaper.enableGui = true;
      panel.enableGui = true;
      wlogout.enableGui = true;
      theme.enableGui = true;
    };

    # --- Web Browsers ---
    home.browser = {
      helium.enableGui = true;
    };

    # --- Media Tools ---
    home.media = {
      mpv.enable = true;
    };

    # --- Desktop Automation ---
    # WSL hosts install the Windows build under the same command name
    home.packages = [pkgs.agent-desktop];
  };
}
