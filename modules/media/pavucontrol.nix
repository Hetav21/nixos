{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Volume Control ---
    environment.systemPackages = [
      pkgs.pavucontrol
    ];
  };
}
