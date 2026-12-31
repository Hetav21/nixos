{
  features.guest.nixos = {pkgs, ...}: {
    # --- Guest Integration Services ---
    services.qemuGuest.enable = true;
    services.spice-vdagentd.enable = true;
    services.spice-webdavd.enable = true;
    services.spice-autorandr = {
      enable = true;
      package = pkgs.spice-autorandr;
    };
  };
}
