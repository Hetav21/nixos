{
  profiles.base.home = {
    lib,
    pkgs,
    ...
  }: {
    home.packages = [
      pkgs.btop
      pkgs.killall
      pkgs.most
      pkgs.wget
      pkgs.tree
    ];

    home.shellAliases = {
      tree = "${lib.getExe pkgs.tree} -a -I .git";
    };
  };
}
