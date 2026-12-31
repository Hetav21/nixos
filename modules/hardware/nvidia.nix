# NVIDIA Proprietary Driver & Acceleration
#
# Configures proprietary NVIDIA drivers, kernel mode-setting, power management,
# hardware video acceleration, CUDA toolkit and the container runtime.
# A hybrid-graphics host sets `hardware.nvidia.prime` itself, since the mode and
# the bus IDs belong to the machine.
{
  features.nvidia.nixos = {
    config,
    lib,
    pkgs,
    ...
  }: {
    # --- Kernel Parameters & DRM Modesetting ---
    boot.kernelParams = [
      "nvidia-drm.modeset=1"
      "nvidia-drm.fbdev=1"
    ];

    # --- Display Server Video Driver ---
    services.xserver.videoDrivers = ["nvidia"];

    # --- Hardware Driver Settings ---
    hardware.nvidia = {
      modesetting.enable = true;
      powerManagement = {
        enable = true;
        finegrained = false;
      };
      open = true;
      nvidiaSettings = true;
      package = lib.mkDefault config.boot.kernelPackages.nvidiaPackages.stable;
    };

    # --- Hardware Video Acceleration ---
    hardware.graphics = {
      extraPackages = [
        pkgs.nvidia-vaapi-driver
        pkgs.libvdpau-va-gl
      ];
    };

    environment.sessionVariables = {
      VDPAU_DRIVER = "nvidia";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      NVD_BACKEND = "direct";
      GBM_BACKEND = "nvidia-drm";
    };

    # --- Container & Compute Tooling ---
    hardware.nvidia-container-toolkit.enable = true;

    environment.systemPackages = [
      pkgs.cudaPackages.cudatoolkit
    ];
  };
}
