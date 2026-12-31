# Package set shared by every host: this flake's overlays on top of nixpkgs.
{config, ...}: {
  profiles.base.nixos.nixpkgs = {
    overlays = builtins.attrValues config.flake.overlays;
    config.allowUnfree = true;
  };
}
