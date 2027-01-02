{inputs, ...}: {
  hosts.nixbook = {
    profiles = ["base" "desktop"];
    features = [
      "antigravity"
      "asus"
      "intel-gpu"
      "nvidia"
      "sunshine"
    ];

    nixos = {
      lib,
      pkgs,
      config,
      ...
    }: {
      imports = [
        ./_hardware-configuration.nix
        inputs.lanzaboote.nixosModules.lanzaboote
      ];

      # --- Boot & Kernel Configuration ---
      boot = {
        kernelPackages = pkgs.linuxPackages_zen;
        kernelModules = ["v4l2loopback"];
        extraModulePackages = with config.boot.kernelPackages; [v4l2loopback];
        kernel.sysctl = {
          "vm.max_map_count" = 2147483642;
        };
        loader = {
          efi = {
            canTouchEfiVariables = true;
            efiSysMountPoint = "/boot";
          };
          systemd-boot.enable = lib.mkForce false;
          grub.enable = lib.mkForce false;
        };
        lanzaboote = {
          enable = true;
          pkiBundle = "/var/lib/sbctl";
        };
        tmp = {
          useTmpfs = true;
          tmpfsSize = "30%";
        };
      };

      # --- Swap & Memory Management ---
      swapDevices = [
        {
          device = "/var/lib/swapfile";
          size = 16 * 1024;
        }
      ];

      # --- Hardware & Graphics Drivers ---
      hardware.graphics = {
        enable = true;
        package = pkgs.mesa;
        enable32Bit = true;
        package32 = pkgs.driversi686Linux.mesa;
      };

      # --- Nix Build Configuration ---
      nix.settings = {
        max-jobs = 4;
        cores = 8;
      };

      # --- Wallpaper ---
      stylix.image = ../../../assets/wallpapers/China.jpeg;

      # --- State Version ---
      system.stateVersion = "25.11";
    };

    home = {
      # --- Git Identity ---
      identity.sshKey = "~/.ssh/id_personal";

      # --- State Version ---
      home.stateVersion = "25.11";
    };
  };
}
