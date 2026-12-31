{
  profiles.base.home = {pkgs, ...}: {
    # --- System Packages ---
    home.packages = [
      # System monitoring and utilities
      pkgs.btop
      pkgs.killall
      pkgs.most
      pkgs.wget

      # System information tools
      pkgs.tree
      pkgs.fastfetch
      pkgs.microfetch
      pkgs.onefetch

      # Filesystem support
      pkgs.ntfs3g
    ];

    # --- System Information Tool Configuration ---
    home.file.".config/fastfetch".source = ./fastfetch;
  };
}
