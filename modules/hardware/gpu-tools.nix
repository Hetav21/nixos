# GPU monitoring and control, independent of the vendor driver in use.
{
  profiles.desktop.nixos = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.nvtopPackages.full
      pkgs.lact
    ];

    # --- GPU Control Daemon ---
    systemd = {
      packages = [pkgs.lact];
      services.lactd.wantedBy = ["multi-user.target"];
    };
  };
}
