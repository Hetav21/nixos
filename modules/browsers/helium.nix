{
  profiles.desktop.home = {pkgs, ...}: {
    # --- Packages ---
    home.packages = [
      pkgs.helium
    ];
  };
}
