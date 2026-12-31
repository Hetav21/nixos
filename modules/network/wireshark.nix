{config, ...}: let
  inherit (config.meta) username;
in {
  features.wireshark.nixos = {pkgs, ...}: {
    # --- Packages ---
    environment.systemPackages = [pkgs.wireshark];

    # --- Programs ---
    programs.wireshark = {
      enable = true;
      dumpcap.enable = true;
      usbmon.enable = true;
    };

    # --- User Groups ---
    users.users.${username}.extraGroups = ["wireshark"];
  };
}
