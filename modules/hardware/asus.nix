# ASUS Laptop Hardware Integration
#
# Configures the ASUS system daemons (asusd, supergfxd) and the ROG Control
# Center application.
{
  features.asus.nixos = {
    # --- System Daemon Configuration ---
    services.supergfxd.enable = true;
    services.asusd.enable = true;

    # --- GUI Configuration ---
    programs.rog-control-center = {
      enable = true;
      autoStart = true;
    };
  };
}
