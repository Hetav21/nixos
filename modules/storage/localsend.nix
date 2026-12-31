{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Packages ---
    environment.systemPackages = [pkgs.localsend];

    # --- Programs ---
    programs.localsend = {
      enable = true;
      openFirewall = true;
    };
  };
}
