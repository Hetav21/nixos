{config, ...}: let
  inherit (config.meta) username;
in {
  profiles.base.nixos = {pkgs, ...}: {
    # --- Packages ---
    environment.systemPackages = [
      pkgs.dive
      pkgs.docker-compose
    ];

    # --- User Groups ---
    users.users.${username}.extraGroups = ["docker"];

    # --- Docker Daemon ---
    virtualisation.docker = {
      enable = true;
      rootless = {
        enable = true;
        setSocketVariable = true;
      };
    };
  };
}
