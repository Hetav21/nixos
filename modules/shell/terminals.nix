{
  profiles.desktop.home = {pkgs, ...}: {
    # --- Terminal Emulators ---
    programs = {
      ghostty = {
        enable = true;
        package = pkgs.ghostty;
      };
    };
  };
}
