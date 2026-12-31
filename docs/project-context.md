# Project Context

Repository identity, component boundaries, runtime wiring, and security contracts for this NixOS configuration flake.

## Product & Ownership

- **System:** Multi-Host NixOS Flake configuration supporting desktop (Asus) and WSL environments with Home Manager, Stylix, and declarative agent toolchains.
- **Owner:** Hetav (`@Hetav21`)
- **Repository Remote:** `git@github.com:Hetav21/nixos.git`
- **Scope Boundary:** Manages operating system configuration, hardware profiles, user dotfiles, encrypted secrets, custom package definitions, and developer environments for all configured hosts.

## Repository Topography & Entry Points

**Source of truth:** [flake.nix](../flake.nix)

- `flake.nix` — Flake entry point declaring inputs and binary caches. Outputs come from the flake-parts modules under `modules/`, which `import-tree` imports automatically.
- `modules/flake/` — Flake-level wiring (supported systems, published outputs).
- `src/core/` — Core system initialization (`system.nix`) and library helper functions (`lib/`).
- `src/hosts/<hostname>/` — Per-host configuration and hardware definitions (e.g. `nixbook`, `nixwslbook`, `nixworkbook`).
- `src/modules/` — Modular configuration components using the `extraLib.modules.mkModule` pattern:
  - `src/modules/system/` — System-level NixOS modules (desktop, hardware, network, productivity, storage, virtualisation, etc.).
  - `src/modules/home/` — Home Manager user modules (browser, desktop, development, media, shell, system).
  - `src/modules/drivers/` — Hardware graphics and vendor driver modules (AMD, Intel, NVIDIA, ASUS).
- `src/pkgs/` — Custom packages and overlays; includes agent skills & resource packages in `src/pkgs/agent-sources`.
- `secrets/` — SOPS-encrypted secret files managed via `sops-nix`.
- `assets/dotfiles/` — Raw dotfile assets managed and symlinked into user environment.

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

**Source of truth:** [docs/operations.md](operations.md) and [src/modules/system/secrets.nix](../src/modules/system/secrets.nix)

- **Secrets Storage:** Encrypted with SOPS (`.sops.yaml`) in `secrets/`. Decryption happens at runtime on target hosts via age keys (`~/.config/sops/age/keys.txt` or `/var/lib/sops-nix/key.txt`).
- **Human Authentication Invariant:** Authentication is strictly human-controlled. Agents must never inspect, read, copy, or print age keys or plaintext secret payloads. Whenever SSH authentication, GPG signing, GitHub push credentials, or token refresh is required, agents must stop and hand off to the human.
