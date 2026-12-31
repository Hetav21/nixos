# Code Style Guidelines

## Layout

Every `.nix` file under `modules/` is a [flake-parts](https://flake.parts) module, and `import-tree` imports all of them. No file lists another, so adding, moving, renaming or splitting a file needs no second edit, only `git add` for a new path ([why](operations.md#add-or-move-configuration)). Each file covers one topic and adds that topic's configuration to a profile, a feature or a host.

**Source of truth:** `modules/flake/layout.nix` (the vocabulary) and `modules/flake/hosts.nix` (how a host is assembled).

| You define | It applies to | Use it for |
| --- | --- | --- |
| `profiles.<profile>` | every host that picks the profile | what a kind of machine always has |
| `features.<feature>` | the hosts that list the feature | hardware drivers and anything only some hosts want |
| `hosts.<host>` | that machine | what the machine picks, and facts true of it alone |

Each of the three has a `nixos` half (a NixOS module) and a `home` half (a Home Manager module for the primary user). A topic that needs both keeps them in one file.

- The profiles are a fixed set declared in `layout.nix`. A misspelt profile name fails evaluation.
- A feature exists once a file defines it. A host that lists an unknown feature fails evaluation, and so does a host that picks no profile.
- Gotcha: when a second file adds to an existing feature, a misspelt name defines a new feature that no host picks. Check the result on a host that picks it.
- A feature may rely on a profile. Say so in a comment at the top of its file.
- Picking is the switch: there are no `enable` options. To take something away from a host, move it from the profile to a feature and list that feature on the hosts that keep it.
- Directories under `modules/` group topics for the reader and carry no meaning to Nix. Put a file where you would look for it.

### Files that are not modules

- A path with a segment starting with `_` is not imported. Use it for a file that is not a flake-parts module, such as a generated `_hardware-configuration.nix` that a host imports itself.
- Raw files a module installs (dotfiles, icons, QML) sit in a directory beside the module, named after the program that reads them, and are referenced with a relative path such as `./<program>/<file>`.
- Package definitions live in `pkgs/`, outside `modules/`.

## Naming Conventions

- Files, features and hosts use kebab-case: `file-manager.nix`, `features.open-webui`.
- Option attributes use camelCase: `sshKey`, `extraConfig`.
- Name a file after the topic it configures, not after the package that happens to provide it today.

## Module Pattern

A module is an attribute set, or a function of the flake-parts arguments when it needs `config` or `inputs`. The `nixos` and `home` values are ordinary NixOS and Home Manager modules.

```nix
# modules/<domain>/<topic>.nix
{
  profiles.desktop.nixos = {pkgs, ...}: {
    environment.systemPackages = [pkgs.<package>];
  };

  profiles.desktop.home = {
    programs.<program>.enable = true;
  };
}
```

An opt-in topic defines a feature instead, and a host lists it:

```nix
# modules/<domain>/<feature>.nix
{
  features.<feature>.nixos = {
    services.<service>.enable = true;
  };
}

# modules/hosts/<host>/configuration.nix
{
  hosts.<host>.features = ["<feature>"];
}
```

### Values shared between files

Read them from the flake-parts `config` in a `let` at the top of the file. Inside a `nixos` or `home` module the name `config` means that module's own configuration, so bind what you need before entering it.

**Source of truth:** `modules/flake/meta.nix`.

```nix
{config, ...}: let
  inherit (config.meta) username;
in {
  profiles.base.nixos = {
    users.users.${username}.extraGroups = ["<group>"];
  };
}
```

Flake inputs are used the same way: a module that needs an upstream NixOS or Home Manager module imports it itself, from `inputs`, in the half that uses it.

### Options

Declare an option only for a value that differs between hosts and that a module has to act on, and declare it inside the `nixos` or `home` module that reads it. Give it a type and a description. When a host only needs to set something NixOS or Home Manager already has an option for, set that option in the host file.

## Best Practices

**DO:**

- Keep a file to one topic, with its NixOS and Home Manager halves together.
- Put configuration in the narrowest place that is still true: a profile if every such machine has it, a feature if some do, the host if one does.
- Use `lib.getExe` for package binaries.
- Use section comments (`# --- Section Name ---`) to mark the blocks of a longer module.
- Describe purpose in comments and descriptions, not the package that currently fills the role.

**DON'T:**

- Add `enable` options, or import one module file from another.
- Pass values into modules through `specialArgs`. Read them from `config`.
- Hardcode the user name or the checkout path. Use `config.meta`.
- Put NixOS options in a `home` half or Home Manager options in a `nixos` half.
- Name specific packages in comments or descriptions (avoid `# GUI Terminal (Ghostty)`). The package changes; the role does not.
