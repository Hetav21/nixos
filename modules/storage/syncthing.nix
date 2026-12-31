{config, ...}: let
  inherit (config.meta) username;
in {
  features.syncthing.nixos = {config, ...}: let
    homeDirectory = config.users.users.${username}.home;
  in {
    # --- Syncthing Service ---
    services.syncthing = {
      enable = true;
      user = username;
      dataDir = homeDirectory;
      configDir = "${homeDirectory}/.config/syncthing";
    };
  };
}
