{
  profiles.base.nixos = let
    extraLocale = "en_IN";
  in {
    # --- Timezone ---
    time.timeZone = "Asia/Kolkata";

    # --- Internationalisation ---
    i18n = {
      defaultLocale = "en_US.UTF-8";
      extraLocaleSettings = {
        LC_ADDRESS = extraLocale;
        LC_IDENTIFICATION = extraLocale;
        LC_MEASUREMENT = extraLocale;
        LC_MONETARY = extraLocale;
        LC_NAME = extraLocale;
        LC_NUMERIC = extraLocale;
        LC_PAPER = extraLocale;
        LC_TELEPHONE = extraLocale;
        LC_TIME = extraLocale;
      };
    };

    # --- Console ---
    console.keyMap = "us";
  };
}
