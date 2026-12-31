{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Packages ---
    environment.systemPackages = [
      pkgs.megasync
      pkgs.megacmd
    ];
  };

  # --- Autostart Entry ---
  profiles.desktop.home.home.file.".config/autostart/mega-sync.desktop".source = ./megasync/mega-sync.desktop;
}
