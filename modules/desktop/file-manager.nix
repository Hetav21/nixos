{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Archive Manager ---
    environment.systemPackages = [pkgs.file-roller];

    # --- File Manager ---
    # programs.thunar installs the build that loads these plugins; listing the
    # plain package as well would shadow it.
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
