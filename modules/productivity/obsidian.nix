{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Packages ---
    environment.systemPackages = [pkgs.obsidian];
  };
}
