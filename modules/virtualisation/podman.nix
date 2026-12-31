{
  features.podman.nixos = {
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
