{config, ...}: let
  inherit (config.meta) username;
in {
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Libvirtd Service ---
    virtualisation.libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        runAsRoot = false;
        swtpm.enable = true;
      };
      extraConfig = ''firewall_backend = "nftables"'';
    };

    # --- User Groups ---
    users.users.${username}.extraGroups = ["libvirtd" "kvm"];

    # --- Firmware Symlinks ---
    systemd.tmpfiles.rules = [
      "L+ /var/lib/qemu/firmware - - - - ${pkgs.qemu}/share/qemu/firmware"
    ];

    # --- Virtual Machine Manager ---
    environment.systemPackages = [
      pkgs.virt-manager
    ];

    virtualisation.spiceUSBRedirection.enable = true;

    programs = {
      virt-manager.enable = true;
      dconf.enable = true;
    };
  };
}
