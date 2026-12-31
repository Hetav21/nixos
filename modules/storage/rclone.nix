# Installs rclone and, once a remote is named, mounts it in the user's home.
{config, ...}: let
  inherit (config.meta) username;
in {
  features.rclone.nixos = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.rcloneMount;
    homeDirectory = config.users.users.${username}.home;
    folderPath = "${homeDirectory}/${cfg.directory}";
  in {
    options.rcloneMount = {
      remote = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "drive:";
        description = "The rclone remote to mount. Leave null to install rclone without a mount.";
      };

      directory = lib.mkOption {
        type = lib.types.str;
        example = "Drive";
        description = "Where to mount the remote, relative to the user's home directory.";
      };
    };

    config = {
      # --- Packages ---
      environment.systemPackages = [pkgs.rclone];

      # --- Systemd Mount Service ---
      systemd.services.rclone-mount = lib.mkIf (cfg.remote != null) {
        enable = true;
        description = "Starts rclone mount";
        wantedBy = ["multi-user.target"];
        after = ["network-online.target"];
        requires = ["network-online.target"];
        serviceConfig = {
          Type = "simple";
          ExecStartPre = "${lib.getExe' pkgs.coreutils "mkdir"} -p ${folderPath}";
          ExecStart = "${lib.getExe pkgs.rclone} mount --vfs-cache-mode full ${cfg.remote} ${folderPath} --allow-non-empty --config ${homeDirectory}/.config/rclone/rclone.conf";
          ExecStop = "${lib.getExe' pkgs.fuse "fusermount"} -u ${folderPath}";
          Restart = "on-failure";
          RestartSec = "10s";
          User = username;
          Group = "users";
          Environment = ["PATH=/run/wrappers/bin/:$PATH"];
        };
      };
    };
  };
}
