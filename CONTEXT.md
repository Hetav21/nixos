# NixOS Configuration

The language for how this flake's configuration is named, grouped, and assigned to the machines it builds.

## Language

**Module**:
A file under `modules/`. Every module is part of one top-level configuration and is imported automatically.
_Avoid_: Component, unit

**Topic**:
The one subject a module configures, such as a browser or the lock screen.
_Avoid_: Category, domain

**Class**:
Which evaluation a piece of configuration belongs to: `nixos` for the machine, `home` for the primary user's Home Manager environment.
_Avoid_: Layer, scope, level

**Half**:
The part of a topic written for one class. A topic can have a `nixos` half, a `home` half, or both, kept in the same module.
_Avoid_: Side, sub-module

**Profile**:
A named set of configuration that every host of one kind shares. A host picks profiles; modules attach topics to them.
_Avoid_: Role, preset, bundle

**Feature**:
Opt-in configuration that a host picks by name, such as a hardware driver or a service only some machines run.
_Avoid_: Option, toggle, driver

**Host**:
A machine this flake builds a complete system for.
_Avoid_: Target, machine config

**Pick**:
What a host does to get a profile or a feature. Picking replaces switching something on with an `enable` option.
_Avoid_: Enable, activate

**Host-local file**:
A host's `local.nix`: committed empty, filled in only on that machine, and never committed with content.
_Avoid_: Local patch, override file
