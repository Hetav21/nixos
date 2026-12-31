# Project Context

Repository identity, component boundaries, runtime wiring, and security contracts for this NixOS configuration flake.

## Product & Ownership

- **System:** Multi-Host NixOS Flake configuration supporting desktop (Asus) and WSL environments with Home Manager, Stylix, and declarative agent toolchains.
- **Owner:** Hetav (`@Hetav21`)
- **Repository Remote:** `git@github.com:Hetav21/nixos.git`
- **Scope Boundary:** Manages operating system configuration, hardware profiles, user dotfiles, encrypted secrets, custom package definitions, and developer environments for all configured hosts.

## Repository Topography & Entry Points

**Source of truth:** [flake.nix](../flake.nix) and [modules/flake/](../modules/flake)

- `flake.nix` — Flake entry point declaring inputs and binary caches. Outputs come from the flake-parts modules under `modules/`, which `import-tree` imports automatically.
- `modules/` — All configuration. Every file is a flake-parts module that adds one topic to a profile, a feature or a host; a topic's NixOS and Home Manager halves share a file. Layout rules: [code-style.md](code-style.md#layout).
  - `modules/flake/` — Flake-level wiring: the profile, feature and host vocabulary, the builder that turns `hosts` into `nixosConfigurations`, shared constants, templates.
  - `modules/hosts/<hostname>/` — What each machine picks, and the configuration true of that machine alone.
  - `modules/nixpkgs/` — nixpkgs configuration and this flake's overlays.
  - The remaining directories group topics by domain and carry no meaning to Nix.
- `pkgs/` — Package definitions, published through an overlay as `pkgs.custom.<name>`; includes agent skills and resource packages in `pkgs/agent-sources`.
- `secrets/` — SOPS-encrypted secret files managed via `sops-nix`.
- `assets/` — Wallpapers (Git LFS) and manual helper scripts. Files a module installs live beside that module instead.
- `templates/` — Project templates published as flake templates.

## Dependencies & Flake Inputs

**Source of truth:** [flake.nix](../flake.nix) and [flake.lock](../flake.lock)

- Core distribution: `nixpkgs` (stable release channel; see `flake.nix`).
- Flake framework: `flake-parts` (flake outputs as a module system) and `import-tree` (imports every file under `modules/`).
- System & Environment: `home-manager`, `stylix`, `sops-nix`, `nixos-wsl`, `lanzaboote`, `nix-flatpak`.
- Agent & Tooling: `inputs.llm-agents` (binary cached agent CLIs), `inputs.nix-skills` (declarative skills & resources), `inputs.t3code` (T3 Code desktop), `vicinae-extensions`, `nixvim`.

## Commands & Verification

**Source of truth:** [docs/commands.md](commands.md)

- Rebuild & Test: `nh os test` (interactive local activation without adding bootloader entry).
- Rebuild & Permanent Switch: `nh os switch` (requires explicit user confirmation).
- Flake Evaluation / Check: `nix eval .#nixosConfigurations.<host>.config.system.build.toplevel --apply 'x: "ok"'` and `nix flake check`.
- Dry Run: `nix build .#nixosConfigurations.<host>.config.system.build.toplevel --dry-run`.

## Security & Authentication Boundaries

**Source of truth:** [docs/operations.md](operations.md) and [modules/security/secrets.nix](../modules/security/secrets.nix)

- **Secrets Storage:** Encrypted with SOPS (`.sops.yaml`) in `secrets/`. Decryption happens at runtime on target hosts with the age key at `secrets/keys.asc` in the checkout, which Git ignores. `~/.config/sops/age/keys.txt` is a link to that file for the `sops` CLI.
- **Human Authentication Invariant:** Authentication is strictly human-controlled. Agents must never inspect, read, copy, or print age keys or plaintext secret payloads. Whenever SSH authentication, GPG signing, GitHub push credentials, or token refresh is required, agents must stop and hand off to the human.
