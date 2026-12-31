# Needs the desktop profile, which provides Flatpak.
{
  features.teams.nixos = {
    # --- Flatpak Applications ---
    services.flatpak.packages = [
      "com.github.IsmaelMartinez.teams_for_linux"
    ];
  };
}
