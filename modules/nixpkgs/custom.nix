# Packages defined in this repository, published as pkgs.custom.<name>.
{
  flake.overlays.custom = final: _prev: {
    custom = import ../../pkgs {pkgs = final;};
  };
}
