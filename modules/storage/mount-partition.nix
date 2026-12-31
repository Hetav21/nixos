# Mounts an extra ext4 data partition at /virt.
{
  features.mount-partition.nixos = {
    config,
    lib,
    ...
  }: {
    options.mountPartition.uuid = lib.mkOption {
      type = lib.types.str;
      example = "4bad9613-0a0b-4f97-9ca9-24a3c414b584";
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
