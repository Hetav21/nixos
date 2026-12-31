{
  extraLib,
  settings,
  ...
} @ args:
extraLib.modules.mkModule args {
  name = "system.network.base";
  hasCli = true;
  hasGui = false;
  cliConfig = {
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
    users.users.${settings.username}.extraGroups = ["networkmanager"];
  };
}
