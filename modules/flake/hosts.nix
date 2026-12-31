# Builds one NixOS configuration per entry in `hosts`.
#
# A host gets the `nixos` half of everything it picks as its NixOS modules, and
# the matching `home` halves as the Home Manager modules of the primary user.
{
  config,
  inputs,
  lib,
  ...
}: let
  inherit (config.meta) username;

  mkHost = hostName: host: let
    units =
      map (profile: config.profiles.${profile}) host.profiles
      ++ map (feature: config.features.${feature}) host.features
      ++ [host];
  in
    inputs.nixpkgs.lib.nixosSystem {
      modules =
        map (unit: unit.nixos) units
        ++ [
          inputs.home-manager.nixosModules.home-manager
          {
            networking.hostName = hostName;

            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              users.${username}.imports = map (unit: unit.home) units;
            };
          }
        ];
    };
in {
  flake.nixosConfigurations = lib.mapAttrs mkHost config.hosts;
}
