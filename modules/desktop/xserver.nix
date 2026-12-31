# X server settings. The session is Wayland, but the keyboard layout is still
# read from here, by XWayland among others.
{
  profiles.desktop.nixos = {
    services.xserver = {
      enable = true;
      exportConfiguration = true;
      xkb = {
        layout = "us";
        variant = "";
      };
      videoDrivers = ["modesetting"];
    };
  };
}
