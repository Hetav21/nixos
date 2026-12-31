{
  profiles.desktop.nixos = {
    services.gnome.gnome-keyring.enable = true;

    # Has Signal keep its database key in the keyring
    environment.sessionVariables.SIGNAL_PASSWORD_STORE = "gnome-libsecret";
  };
}
