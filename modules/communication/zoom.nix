{
  features.zoom.nixos = {pkgs, ...}: {
    # --- Zoom Video Conferencing ---
    environment.systemPackages = [
      pkgs.zoom-us
    ];
  };
}
