{extraLib, ...} @ args:
extraLib.modules.mkProfileModule args {
  name = "profiles.system.wsl";
  description = "WSL profile with CLI/TUI only";

  profileConfig = {
    # --- Core System ---
    system.nix.settings.enable = true;
    system.nix.ld.enable = true;
    system.locale.enable = true;
    system.secrets.enable = true;

    # --- Theming ---
    system.stylix.enable = true;

    # --- CLI/TUI Tools & Virtualisation ---
    system.virtualisation.docker.enable = true;

    # --- Miscellaneous Utilities ---
    system.misc = {
      locate.enable = true;
      cron.enable = true;
      gnupg.enable = true;
    };

    # --- Power & Sleep ---
    systemd = {
      sleep.settings.Sleep = {
        AllowSuspend = "no";
        AllowHibernation = "no";
        AllowHybridSleep = "no";
        AllowSuspendThenHibernate = "no";
      };

      targets = {
        sleep.enable = false;
        suspend.enable = false;
        hibernate.enable = false;
        hybrid-sleep.enable = false;
        suspend-then-hibernate.enable = false;
      };
    };
  };
}
