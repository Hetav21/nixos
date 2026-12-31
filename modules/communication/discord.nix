{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Discord Clients ---
    environment.systemPackages = [
      pkgs.discord
      pkgs.vesktop
    ];
  };
}
