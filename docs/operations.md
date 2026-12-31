# Infrastructure Operations

Thin index of cross-cutting workflows. Where a topic has an owning doc, the link is authoritative — this file doesn't restate details.

## Security Considerations

- **Never commit decrypted secrets**
- Use `sops-nix` for secret management
- Keep SSH keys and API tokens in `secrets/` only

## Git Workflow

- **Never work directly on `main`**: Always create and switch to a branch before making changes:
  ```bash
  git switch -c <branch-name>
  ```
- Make all changes, test, and commit on the branch instead of `main`.
- **Ship Protocol (PR & Merge Gate)**: Once changes and verification are complete, the agent presents an interactive release gate (`ask_question` or keyword `ship`). Upon approval, the agent autonomously commits, pushes, creates the PR, triggers & addresses CodeRabbit reviews, merges, and pulls fresh `main`. See [AGENTS.md](../AGENTS.md#release-gate-protocol-ship-workflow).

## Add or Move Configuration

Layout rules and examples: [docs/code-style.md](code-style.md#layout).

```
1. Add or edit one file under modules/ for the topic
2. Attach it to a profile, or define a feature and list it on the hosts that want it
3. Check every host: nix flake check
```

To see what one host ends up with, evaluate the option on that host:

```bash
nix eval .#nixosConfigurations.<host>.config.<option>
```

## Host-Local Additions

Configuration that must stay on one machine and never reach the repository goes in its own file, so that no shared file is edited there.

**Source of truth:** `.gitignore` (the `*.local.nix` rule).

- Create `modules/hosts/<host>/<name>.local.nix` and define `hosts.<host>.nixos` and `hosts.<host>.home` in it. Definitions merge with the tracked ones, so the file only states what differs. Use `lib.mkForce` to replace a value a shared module sets.
- Git ignores `*.local.nix`, and a flake only sees files in the Git index. Register the file once, without staging its content:
  ```bash
  git add --intent-to-add --force modules/hosts/<host>/<name>.local.nix
  ```
- Gotcha: once registered, `git add -A` and `git commit -a` would stage the file, and `git reset --hard` deletes it. Keep a copy outside the checkout. CI rejects any tracked `*.local.nix`.

## Update Flake Input

- Routine updates: `nix flake update` (or `nh os switch --update`) — see [docs/commands.md](commands.md).
- One-off single input: `nix flake update <input>`

## Add Custom Package

Package definitions live in `pkgs/`, exposed via overlay as `pkgs.custom.<name>`.

**Source of truth:** `pkgs/default.nix` and `modules/nixpkgs/`.

## Add/Modify Secret

sops workflow: secrets defined in `modules/security/secrets.nix`, encrypted payloads stored in `secrets/` with `.sops.yaml`.

## Binary Caches & CI Evaluation

Substituters in `flake.nix` (`nixConfig`) provide prebuilt binaries when building locally or switching configurations.

- **Evaluation vs Building**: Binary caches (like Cachix) are only queried when realizing (downloading/building) store paths.
- **Import From Derivation (IFD)**: The only scenario where Nix contacts a binary cache during evaluation is if a configuration uses IFD (where Nix must build a package mid-evaluation to read its output into another Nix expression).
  - This configuration does not use IFD.
  - Flake checks restrict/forbid IFD by default.
  - Therefore, CI evaluation requires no Cachix credentials or dedicated cache actions.
