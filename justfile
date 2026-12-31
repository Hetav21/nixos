set shell := ["bash", "-uc"]

# --- Flake Input Update Groups ---
# The one place the groups are spelled out. The `manual` inputs belong to no
# group: they are updated by name or with `update-all`.

stable := "nixpkgs home-manager stylix"
unstable := "nixpkgs-unstable helium-flake vicinae-extensions"
apps := "nixvim llm-agents t3code"
system := "flake-parts import-tree sops-nix lanzaboote nixos-wsl nix-flatpak nix-index-database"
manual := "nur nix-skills"

# Show available commands and documentation
default:
    @just --list

# Display defined flake input classification groups
groups:
    @echo "Flake Input Update Groups:"
    @echo "  stable   : {{ stable }}"
    @echo "  unstable : {{ unstable }}"
    @echo "  apps     : {{ apps }}"
    @echo "  system   : {{ system }}"
    @echo "  manual   : {{ manual }} (excluded from automated group updates)"

# Print the inputs a group stands for; any other word is one input's own name
_inputs group:
    #!/usr/bin/env bash
    case "{{ group }}" in
        stable) echo "{{ stable }}" ;;
        unstable) echo "{{ unstable }}" ;;
        apps) echo "{{ apps }}" ;;
        system) echo "{{ system }}" ;;
        all) echo "{{ stable }} {{ unstable }} {{ apps }} {{ system }}" ;;
        *) echo "{{ group }}" ;;
    esac

# Update flake inputs by group ('stable', 'unstable', 'apps', 'system', 'all') or single input
update group="all":
    #!/usr/bin/env bash
    set -euo pipefail
    inputs=$({{ just_executable() }} --justfile {{ justfile() }} _inputs "{{ group }}")
    # An empty name would make this update every input, the manual ones included
    if [ -z "$inputs" ]; then
        echo "Name a group or an input, or use 'just update-all'." >&2
        exit 1
    fi
    echo "Updating: $inputs"
    nix flake update $inputs

# Update all flake inputs unconditionally (including manual / personal inputs)
update-all:
    nix flake update

# Run `nh os <action>`, updating a group or single input first when one is given
_rebuild action group:
    #!/usr/bin/env bash
    set -euo pipefail
    flags=()
    if [ -n "{{ group }}" ]; then
        for input in $({{ just_executable() }} --justfile {{ justfile() }} _inputs "{{ group }}"); do
            flags+=(-U "$input")
        done
    fi
    nh os {{ action }} "${flags[@]}"

# Build and activate configuration, optionally updating a group first
switch group="": (_rebuild "switch" group)

# Build and activate temporarily without bootloader entry (test workflow)
test group="": (_rebuild "test" group)

# Build and add bootloader entry without activating now
boot:
    nh os boot

# Dry-run build for a host (default: current host)
dry host="$(hostname)":
    nix build --dry-run .#nixosConfigurations.{{host}}.config.system.build.toplevel

# Build system toplevel derivation for a host (default: current host)
build host="$(hostname)":
    nh os build -H {{host}}

# Fast evaluation and syntax check without building (default: current host)
eval host="$(hostname)":
    nix eval .#nixosConfigurations.{{host}}.config.system.build.toplevel.drvPath

# Validate flake syntax, inputs, and all host configurations
check:
    nix flake check

# Format Nix files using Alejandra (default: current directory)
format path=".":
    alejandra {{path}}

alias fmt := format

# Show detailed evaluation error trace (default: current host)
trace host="$(hostname)":
    nix eval .#nixosConfigurations.{{host}}.config.system.build.toplevel --show-trace

# Roll back system to previous generation or specific generation number
rollback gen="":
    #!/usr/bin/env bash
    set -euo pipefail
    if [ -z "{{gen}}" ]; then
        nh os rollback
    else
        nh os rollback --to "{{gen}}"
    fi

# Remove old generations (default keep: 5)
clean keep="5":
    nh clean all --keep {{keep}}

# Clean old generations and deduplicate/optimise the Nix store
optimise:
    nh clean all --optimise

# Search packages on search.nixos.org via nh
search pkg:
    nh search {{pkg}}
