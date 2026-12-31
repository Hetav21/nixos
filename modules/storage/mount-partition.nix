# Mounts an extra ext4 data partition at /virt.
{
  features.mount-partition.nixos = {
    config,
    lib,
    ...
  }: {
    options.mountPartition.uuid = lib.mkOption {
      type = lib.types.str;
      example = "00000000-0000-0000-0000-000000000000";
      description = "Filesystem UUID of the partition to mount at /virt.";
    };

    config = {
      # --- Storage Drivers ---
      boot.initrd.availableKernelModules = [
        "thunderbolt"
        "vmd"
        "nvme"
        "usb_storage"
        "sd_mod"
      ];

      # --- Filesystem Mounts ---
      fileSystems."/virt" = {
        device = "/dev/disk/by-uuid/${config.mountPartition.uuid}";
        fsType = "ext4";
      };
    };
  };
}
