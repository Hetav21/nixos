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
3. Add a new path to Git: git add <file>
4. Check every host: nix flake check
```

Gotcha: a flake in a Git checkout holds only the files Git knows. A file that is still untracked is left out without an error or a warning, so the check can pass without it. The same goes for the new path of a file moved without `git mv`. `git add -N <file>` is enough when the content should stay unstaged.

To see what one host ends up with, evaluate the option on that host:

```bash
nix eval .#nixosConfigurations.<host>.config.<option>
```

## Add a Host

A host is a directory under `modules/hosts/` whose files define `hosts.<host>`.

**Source of truth:** `modules/flake/hosts.nix`, the hosts under `modules/hosts/` and the `eval-hosts` matrix in `.github/workflows/ci.yml`.

```nix
# modules/hosts/<host>/configuration.nix
{
  hosts.<host> = {
    profiles = ["base" "<profile>"];

    nixos = {
      nixpkgs.hostPlatform = "<system>";
      system.stateVersion = "<release>";
    };

    home = {
      identities.personal.sshKey = "<private key path>";
      home.stateVersion = "<release>";
    };
  };
}
```

A host like this evaluates with the `wsl` profile. A machine with its own hardware adds its file systems and boot loader, normally the output of `nixos-generate-config` in a file the host imports itself: [code-style.md](code-style.md#files-that-are-not-modules).

- `base` is not implied. It declares options that the other profiles and the host set, so a host without it fails evaluation.
- `identities.personal.sshKey` has no default. Without it evaluation fails with "was accessed but has no value defined".
- A host with the `desktop` profile also sets `stylix.image` in its `nixos` half. Without it evaluation fails with `cannot coerce null to a string`, which does not name the option.
- List the host in the `eval-hosts` matrix. `nix flake check` evaluates every host either way; the matrix gives each one its own CI job.
- `git add` the new files before checking, as above.

## Host-Local Additions

Configuration that must stay on one machine and never reach the repository goes in that host's `local.nix`, so that no shared file is edited there.

**Source of truth:** `modules/hosts/<host>/local.nix` and the "Check host-local files are empty" step in `.github/workflows/ci.yml`.

- The file is committed as an empty module. On the machine, define `hosts.<host>.nixos` and `hosts.<host>.home` in it and leave the change uncommitted. Definitions merge with the tracked ones, so the file only states what differs. Use `lib.mkForce` to replace a value a shared module sets.
- This works because the file is tracked. A flake reads tracked files as the working tree has them, and the repository never changes this one, so `git pull` does not conflict with it. `git pull --rebase` needs `--autostash`.
- A host that has no `local.nix` yet gets one by committing the empty file first.
- Check the result with `nix eval .#nixosConfigurations.<host>.config.<option>`.

Gotchas:

- Do not hide the edit with `git update-index --skip-worktree` or `--assume-unchanged`. Nix then treats the checkout as clean and reuses its cached evaluation, so later edits to the file are ignored until the next commit or pull.
- `git add -A`, `git add .`, `git commit -a` and the `gac` shell helper stage the file like any other change, and `git reset --hard` discards it. Keep a copy outside the checkout.
- On a machine that never publishes, switch pushing off: `git remote set-url --push origin no-push`.
- CI fails when a committed `local.nix` is not empty. That detects a leak after the push; it does not prevent one.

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
