{extraLib, ...} @ args:
extraLib.modules.mkModule args {
  name = "system.virtualisation.podman";
  cliConfig = {
    # --- Container Runtime ---
    virtualisation = {
      containers.enable = true;
      podman = {
        enable = true;
        dockerCompat = false;
        defaultNetwork.settings.dns_enabled = true;
      };
    };
  };
}
