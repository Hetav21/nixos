# Unlocks LUKS volumes with a keyfile on a USB stick.
#
# Not usable as it stands: a host that picks this feature fails evaluation,
# because `boot.initrd.postDeviceCommands` no longer has any effect.
#
# TODO: Modernize USB keyfile decryption for systemd-initrd (Lanzaboote).
# With `boot.initrd.systemd.enable = true`:
# 1. `postDeviceCommands` and `preLVM = false` fail assertions in systemd stage 1.
# 2. Use `boot.initrd.systemd.mounts` for declarative USB mounting under `/key`.
# 3. Explicitly specify `device = "/dev/disk/by-uuid/<uuid>"` on each LUKS entry.
# 4. Take the USB UUID and the LUKS devices as options instead of fixing them here.
{
  features.disk-decryption.nixos = {lib, ...}: let
    primaryUsbId = "A31A-87EC";
    backupUsbId = "A31A-87EC";
  in {
    # --- Initrd Kernel Modules ---
    boot.initrd.kernelModules = [
      "uas"
      "usbcore"
      "usb_storage"
      "vfat"
      "nls_cp437"
      "nls_iso8859_1"
    ];

    # --- USB Key Mounting ---
    boot.initrd.postDeviceCommands = lib.mkBefore ''
      mkdir -m 0755 -p /key
      sleep 2
      mount -n -t vfat -o ro `findfs UUID=${primaryUsbId}` /key || mount -n -t vfat -o ro `findfs UUID=${backupUsbId}` /key
    '';

    # --- LUKS Keyfile Configuration ---
    boot.initrd.luks.devices = {
      "luks-6f996364-18a9-457c-8914-3203ed6b7fb4" = {
        keyFile = "/key/keys";
        preLVM = false;
      };
      "luks-92eff85b-8a75-4ead-a093-4c39c2a7f620" = {
        keyFile = "/key/keys";
        preLVM = false;
      };
    };
  };
}
