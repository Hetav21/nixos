# Transitional bridge: publishes the flake outputs exactly as flake.nix built
# them before flake-parts, so that adopting the framework changes no host.
{
  inputs,
  self,
  ...
}: let
  inherit (inputs.nixpkgs) lib;

  extraLib = import ../../src/lib {
    inherit self lib inputs;
    inherit (self) outputs;
  };

  # Host settings
  commonSettings = import ../../src/config/common.nix;
  nixbookSettings = extraLib.hosts.mkHostSettings commonSettings (import ../../src/hosts/nixbook/settings.nix);
  nixwslbookSettings = extraLib.hosts.mkHostSettings commonSettings (import ../../src/hosts/nixwslbook/settings.nix);
  nixworkbookSettings = extraLib.hosts.mkHostSettings commonSettings (import ../../src/hosts/nixworkbook/settings.nix);

  inherit (extraLib.hosts) mkSystem;
in {
  flake = {
    lib = extraLib;
    templates = import ../../templates;
    overlays = import ../../src/overlays {
      inherit inputs;
      settings = commonSettings;
    };

    # --- System Configurations ---
    nixosConfigurations = {
      nixbook = mkSystem {
        settings = nixbookSettings;
        extraModules = extraLib.modules.desktop;
      };

      nixwslbook = mkSystem {
        settings = nixwslbookSettings;
        extraModules = extraLib.modules.wsl;
      };

      nixworkbook = mkSystem {
        settings = nixworkbookSettings;
        extraModules = extraLib.modules.wsl;
      };
    };
  };
}
