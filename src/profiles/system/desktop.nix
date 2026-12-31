{extraLib, ...} @ args:
extraLib.modules.mkProfileModule args {
  name = "profiles.system.desktop";
  description = "Desktop profile with all features";

  profileConfig = {
    # --- Core System ---
    system.nix.settings.enable = true;
    system.nix.ld.enable = true;
    system.locale.enable = true;
    system.secrets.enable = true;

    # --- Theming ---
    system.stylix.enable = true;

    # --- Virtualisation ---
    system.virtualisation = {
      docker.enable = true;
      libvirtd.enable = true;
      virt-manager.enableGui = true;
    };

    # --- Networking ---
    system.network = {
      base.enable = true;
      applet.enableGui = true;
    };

    # --- Storage & File Sharing ---
    system.storage = {
      localsend.enableGui = true;
      megasync.enableGui = true;
    };

    # --- Media & Graphics ---
    system.media = {
      pavucontrol.enableGui = true;
      obs.enableGui = true;
      graphics.enableGui = true;
      spotify.enableGui = true;
      stremio.enableGui = true;
    };

    # --- Productivity ---
    system.productivity = {
      thunar.enableGui = true;
      office.enableGui = true;
      obsidian.enableGui = true;
    };

    # --- Communication ---
    system.communication = {
      discord.enableGui = true;
    };

    # --- Web Browsers ---
    system.browser = {
      brave.enableGui = true;
      chrome.enableGui = true;
      edge.enableGui = true;
    };

    # --- Miscellaneous Utilities ---
    system.misc = {
      locate.enable = true;
      cron.enable = true;
      gnupg.enable = true;
    };

    # --- Desktop Environment & Hardware ---
    system.desktop = {
      enable = true;
      flatpak.enableGui = true;
    };
    system.hardware.base.enable = true;
  };
}
