{extraLib, ...} @ args:
extraLib.modules.mkCategoryModule args {
  name = "system.productivity";
  imports = [
    ./obsidian.nix
    ./office.nix
    ./teams.nix
    ./thunar.nix
  ];
  hasGui = true;
  guiDescription = "Enable GUI productivity applications";
  guiChildren = [
    "obsidian"
    "office"
    "teams"
    "thunar"
  ];
}
