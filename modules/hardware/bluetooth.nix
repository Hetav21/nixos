{
  profiles.desktop.nixos = {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };

    # --- Tray Applet & Device Manager ---
    services.blueman.enable = true;
  };
}
