{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Printing Services ---
    # NIXPKGS_ALLOW_UNFREE=1 nix-shell -p hplipWithPlugin --run 'sudo -E hp-setup'
    services.printing = {
      enable = true;
      drivers = [pkgs.hplipWithPlugin];
    };

    # --- Scanner (SANE) Support ---
    hardware.sane = {
      enable = true;
      extraBackends = [pkgs.sane-airscan];
      disabledDefaultBackends = ["escl"];
    };

    environment.systemPackages = [pkgs.hplip];

    # --- Driverless Printing over USB ---
    services.ipp-usb.enable = true;
  };
}
