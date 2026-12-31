{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Packages ---
    environment.systemPackages = [
      pkgs.virt-manager
    ];

    # --- Virtualisation & Tools ---
    virtualisation.spiceUSBRedirection.enable = true;

    programs = {
      virt-manager.enable = true;
      dconf.enable = true;
    };
  };
}
