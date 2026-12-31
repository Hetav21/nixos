{extraLib, ...} @ args:
extraLib.modules.mkCategoryModule args {
  name = "home.system";
  imports = [
    ./packages.nix
    ./settings.nix
  ];
  hasCli = true;
  cliDescription = "Enable all system utilities and packages";
  cliChildren = [
    "packages"
    "settings"
  ];
}
