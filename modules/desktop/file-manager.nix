{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Packages ---
    environment.systemPackages = [
      pkgs.thunar
      pkgs.file-roller
    ];

    # --- Programs ---
    programs.thunar = {
      enable = true;
      plugins = [
        pkgs.thunar-archive-plugin
        pkgs.thunar-volman
      ];
    };

    # --- Trash, Mounts & Network Locations ---
    services.gvfs.enable = true;
  };
}
