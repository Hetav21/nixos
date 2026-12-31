{
  profiles.base.home = {pkgs, ...}: {
    home.packages = [pkgs.ntfs3g];
  };
}
