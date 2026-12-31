{inputs, ...}: {
  profiles.desktop.nixos = {
    imports = [inputs.nix-flatpak.nixosModules.nix-flatpak];

    # --- Flatpak Service ---
    services.flatpak = {
      enable = true;
      uninstallUnmanaged = true;
      update.auto = {
        enable = true;
        onCalendar = "daily";
      };
      packages = [
        "io.github.flattool.Warehouse"
        "com.github.tchx84.Flatseal"
      ];
    };
  };
}
