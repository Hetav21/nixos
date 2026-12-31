{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Power Services ---
    services.upower.enable = true;
    services.auto-cpufreq = {
      enable = true;
      settings = {
        battery = {
          governor = "powersave";
          turbo = "never";
        };
        charger = {
          governor = "performance";
          turbo = "auto";
        };
      };
    };

    # --- Power Management & Diagnostics ---
    powerManagement.enable = true;
    environment.systemPackages = [pkgs.powertop];

    # --- Power Key & Lid ---
    services.logind.settings.Login = {
      HandlePowerKey = "suspend";
      HandleLidSwitch = "lock";
    };
  };
}
