# Intel Graphics Acceleration Module
#
# Configures VA-API media drivers, hardware video processing runtimes,
# and 32-bit acceleration libraries for Intel integrated graphics.
{
  features.intel-gpu.nixos = {pkgs, ...}: {
    # --- Hardware Video Acceleration ---
    hardware.graphics = {
      extraPackages = [
        pkgs.intel-media-driver
        pkgs.vpl-gpu-rt
        pkgs.libvdpau-va-gl
        pkgs.libva-vdpau-driver
      ];

      extraPackages32 = [
        pkgs.pkgsi686Linux.intel-media-driver
      ];
    };

    environment.sessionVariables = {
      ANV_VIDEO_DECODE = "1";
      LIBVA_DRIVER_NAME = "iHD";
    };
  };
}
