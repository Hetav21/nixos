{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Brave Browser ---
    environment.systemPackages = [
      pkgs.brave
    ];
  };
}
