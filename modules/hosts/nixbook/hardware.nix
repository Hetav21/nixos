# Hardware specific to nixbook, an ASUS ROG Zephyrus G16 with hybrid graphics.
# The drivers themselves are the features this host picks in configuration.nix.
{
  hosts.nixbook.nixos = {
    # --- NVIDIA PRIME (Render Offload) ---
    hardware.nvidia.prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };
}
