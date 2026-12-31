# The vocabulary every other file under modules/ speaks.
#
#   profiles.<profile>.{nixos,home}   shared by every host that picks the profile
#   features.<feature>.{nixos,home}   opt-in, picked host by host
#   hosts.<host>                      a machine: what it picks, plus its own configuration
#
# `nixos` holds a NixOS module and `home` a Home Manager module for the primary
# user. A file contributes by defining any of these, and definitions of the same
# name merge, so one topic can keep both of its halves in a single file.
{
  config,
  lib,
  ...
}: let
  inherit (lib) mkOption types;

  classes = {
    nixos = mkOption {
      type = types.deferredModule;
      default = {};
      description = "NixOS module, applied machine-wide.";
    };
    home = mkOption {
      type = types.deferredModule;
      default = {};
      description = "Home Manager module, applied to the primary user.";
    };
  };

  halves = types.submodule {options = classes;};

  profile = description:
    mkOption {
      type = halves;
      default = {};
      inherit description;
    };

  pick = what: names:
    mkOption {
      type = types.listOf (types.enum names);
      default = [];
      description = "The ${what} this host picks.";
    };
in {
  options = {
    # Profiles are a fixed set, so a misspelt profile name fails evaluation
    # instead of silently configuring nothing.
    profiles = {
      base = profile "Configuration for every host.";
      desktop = profile "Configuration for hosts with a graphical session on real hardware.";
      wsl = profile "Configuration for hosts running under WSL.";
    };

    features = mkOption {
      type = types.lazyAttrsOf halves;
      default = {};
      description = "Opt-in configuration, such as hardware drivers and services only some hosts want.";
    };

    hosts = mkOption {
      type = types.lazyAttrsOf (types.submodule {
        options =
          classes
          // {
            profiles = pick "profiles" (lib.attrNames config.profiles);
            features = pick "features" (lib.attrNames config.features);
          };
      });
      default = {};
      description = "Machines this flake builds, keyed by hostname.";
    };
  };
}
