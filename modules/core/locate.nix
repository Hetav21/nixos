{config, ...}: let
  inherit (config.meta) username;
in {
  profiles.base.nixos = {pkgs, ...}: {
    # --- Locate Service ---
    services.locate = {
      enable = true;
      package = pkgs.mlocate;
    };

    # --- User Groups ---
    users.users.${username}.extraGroups = ["mlocate"];
  };
}
