{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- OBS Studio ---
    environment.systemPackages = [
      pkgs.obs-studio
    ];
  };
}
