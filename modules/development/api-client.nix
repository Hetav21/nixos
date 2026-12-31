{
  profiles.desktop.home = {pkgs, ...}: {
    home.packages = [pkgs.bruno];
  };
}
