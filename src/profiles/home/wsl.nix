{
  extraLib,
  pkgs,
  ...
} @ args:
extraLib.modules.mkProfileModule args {
  name = "profiles.home.wsl";
  description = "Consolidated WSL home profile";

  profileConfig = {
    # --- System Settings & Utilities ---
    home.system = {
      packages.enable = true;
      settings.enable = true;
    };

    # --- Development Tools ---
    home.development = {
      git.enable = true;
      neovim.enable = true;
      ssh.enable = true;
      agents.enable = true;
      misc.enable = true;
    };

    # --- Shell & CLI Tools ---
    home.shell = {
      shells.enable = true;
      tmux.enable = true;
      tools.enable = true;
      newsboat.enable = true;
    };

    # Theming writes desktop settings to dconf by default. Without the system's
    # dconf D-Bus service, loading them aborts Home Manager activation.
    dconf.enable = false;

    # --- WSL Packages ---
    home.packages = [
      pkgs.custom.antigravity-wsl-shim
      # Drives the Windows desktop, as the Linux build would only see WSLg windows
      pkgs.custom.agent-desktop-windows
    ];
  };
}
