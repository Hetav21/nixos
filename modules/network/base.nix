{config, ...}: let
  inherit (config.meta) username;
in {
  profiles.desktop.nixos = {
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
  };
}
