# AMD Radeon GPU & ROCm Acceleration Module
#
# Configures the amdgpu video driver and ROCm HIP runtime symlinks
# for GPU compute and graphics acceleration.
{
  features.amd-gpu.nixos = {pkgs, ...}: {
    # X11 / Wayland video driver
    services.xserver.videoDrivers = ["amdgpu"];

    # ROCm HIP runtime compatibility symlink
    systemd.tmpfiles.rules = [
      "L+ /opt/rocm/hip - - - - ${pkgs.rocmPackages.clr}"
    ];
  };
}
