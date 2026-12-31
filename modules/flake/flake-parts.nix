# Flake framework setup: enables `flake.modules`, where every feature stores
# its NixOS and Home Manager modules, and declares the supported systems.
{inputs, ...}: {
  imports = [inputs.flake-parts.flakeModules.modules];

  systems = ["x86_64-linux"];
}
