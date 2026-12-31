{extraLib, ...} @ args:
extraLib.modules.mkCategoryModule args {
  name = "system.storage";
  imports = [
    ./localsend.nix
    ./megasync.nix
    ./onedrive.nix
    ./rclone.nix
    ./syncthing.nix
  ];
  hasCli = true;
  cliDescription = "Enable essential storage tools and sync services (CLI)";
  cliChildren = [
    "rclone"
    "syncthing"
  ];
  hasGui = true;
  guiDescription = "Enable GUI cloud and sync clients";
  guiChildren = [
    "localsend"
    "megasync"
    "onedrive"
  ];
}
