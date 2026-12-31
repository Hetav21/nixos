{config, ...}: let
  inherit (config.meta) username;
in {
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Network Configuration ---
    networking = {
      networkmanager.enable = true;
      nameservers = [
        "1.1.1.1"
        "8.8.8.8"
      ];
      firewall.enable = true;
    };

    # --- User Groups ---
    users.users.${username}.extraGroups = ["networkmanager"];

    # --- Tray Applet ---
    environment.systemPackages = [pkgs.networkmanagerapplet];
  };
}
