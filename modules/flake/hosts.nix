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
    picked =
      map (profile: config.profiles.${profile}) host.profiles
      ++ map (feature: config.features.${feature}) host.features
      ++ [host];
  in
    inputs.nixpkgs.lib.nixosSystem {
      modules =
        map (part: part.nixos) picked
        ++ [
          inputs.home-manager.nixosModules.home-manager
          {
            networking.hostName = hostName;

            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              users.${username}.imports = map (part: part.home) picked;
            };
          }
        ];
    };

  # A second file that extends a host under a misspelt name would otherwise
  # create an empty host and leave the real one without its configuration.
  unprofiled = lib.attrNames (lib.filterAttrs (_: host: host.profiles == []) config.hosts);
in {
  flake.nixosConfigurations =
    lib.throwIf (unprofiled != [])
    "These hosts pick no profile, which usually means a misspelt host name: ${lib.concatStringsSep ", " unprofiled}"
    (lib.mapAttrs mkHost config.hosts);
}
