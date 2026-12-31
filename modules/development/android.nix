{config, ...}: let
  inherit (config.meta) username;
in {
  features.android.nixos = {pkgs, ...}: {
    # --- Packages ---
    environment.systemPackages = [pkgs.android-tools];

    # --- User Groups ---
    users.users.${username}.extraGroups = ["adbusers"];
  };
}
