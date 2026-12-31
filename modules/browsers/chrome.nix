{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Google Chrome ---
    environment.systemPackages = [
      pkgs.google-chrome
    ];
  };
}
