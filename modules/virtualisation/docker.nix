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

  profiles.base.home = {
    lib,
    pkgs,
    ...
  }: {
    # --- Terminal UI ---
    home.packages = [pkgs.lazydocker];

    home.shellAliases = {
      lzd = "${lib.getExe pkgs.lazydocker}";
    };

    # --- Nushell Docker Helpers ---
    programs.nushell.extraConfig = ''
      def "docker-clean" [] {
        print "Cleaning Docker..."
        docker container prune -f
        docker image prune -f
        docker network prune -f
        docker volume prune -f
        print "Docker clean complete."
      }
      def "docker-rmi-all" [] {
        print "Removing all Docker images (this may take a while)..."
        let image_ids = (docker images -q)
        if ($image_ids | is-empty) {
          print "No Docker images to remove."
        } else {
          docker rmi $image_ids
        }
        print "All Docker images removed."
      }
    '';
  };
}
