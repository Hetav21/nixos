{
  features.onedrive.nixos = {pkgs, ...}: {
    # --- Packages ---
    environment.systemPackages = [pkgs.onedrive];
  };
}
