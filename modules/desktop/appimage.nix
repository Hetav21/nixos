{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- AppImage & FUSE Support ---
    environment.systemPackages = [pkgs.appimage-run];

    programs.fuse.userAllowOther = true;

    programs.appimage = {
      enable = true;
      binfmt = true;
    };
  };
}
