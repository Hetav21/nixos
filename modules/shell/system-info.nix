{
  profiles.base.home = {
    lib,
    pkgs,
    ...
  }: {
    home.packages = [
      pkgs.fastfetch
      pkgs.microfetch
      pkgs.onefetch
    ];

    home.shellAliases = {
      ff = "${lib.getExe pkgs.fastfetch}";
    };

    home.file.".config/fastfetch".source = ./fastfetch;
  };
}
