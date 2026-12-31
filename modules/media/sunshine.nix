{config, ...}: let
  inherit (config.meta) username;
in {
  features.sunshine.nixos = {
    # --- Sunshine Game & Desktop Streaming Service ---
    services.sunshine = {
      enable = true;
      autoStart = false;
      capSysAdmin = true;
      openFirewall = true;
    };

    # --- User Permissions ---
    users.users.${username}.extraGroups = ["uinput"];
  };
}
