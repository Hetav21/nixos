{config, ...}: let
  inherit (config.meta) username;
in {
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

    # At boot, Home Manager loads desktop settings on a temporary D-Bus session
    # before anyone is logged in. That would start these services there too, and
    # they can crash as it ends, leaving a dead mount at ~/.gvfs. Activation only
    # needs local files; the login session still starts its own.
    systemd.services."home-manager-${username}".environment.GIO_USE_VFS = "local";
  };
}
