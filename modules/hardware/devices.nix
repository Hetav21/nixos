# Devices and maintenance every physical machine needs.
{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Input Devices ---
    services.libinput.enable = true;
    hardware.logitech.wireless = {
      enable = true;
    };

    # --- Thunderbolt ---
    services.hardware.bolt = {
      enable = true;
      package = pkgs.bolt;
    };

    # --- Firmware Updates ---
    services.fwupd.enable = true;

    # --- SSD Maintenance ---
    services.fstrim.enable = true;

    # --- Backlight Control ---
    environment.systemPackages = [pkgs.brightnessctl];
  };
}
