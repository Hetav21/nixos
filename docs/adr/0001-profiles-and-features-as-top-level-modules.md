# Profiles and features as top-level modules

Configuration used to live in two parallel trees split by class (`src/modules/system` and `src/modules/home`), behind a module factory that generated `enable` and `enableGui` options, with profiles that switched those options on and host values passed in through `specialArgs`. One topic was spread over two trees, adding a tool took edits in four files, and nothing could be read as a plain NixOS or Home Manager module. We adopted the [dendritic pattern](https://github.com/mightyiam/dendritic): every file under `modules/` is a flake-parts module, imported automatically, that covers one topic and attaches both of its halves to a profile, a feature or a host.

The profile, feature and host vocabulary is declared as options of the top-level configuration rather than taken from flake-parts' free-form `flake.modules`. Profiles are a fixed set, so a misspelt profile is an evaluation error instead of configuration that silently applies to nothing.

## Considered Options

- **Class-first trees (the previous layout).** Every path stated its class, but each topic was split in two and tied together only by naming.
- **Category directories around the existing factory.** Co-locates a topic's files and changes no derivation, but keeps the factory, the `enable` options, the aggregator files and `specialArgs`, and needs exceptions wherever the option path and the directory disagree.
- **`flake.modules.<class>.<name>` with one name per topic.** The usual dendritic spelling. Rejected for two reasons: hosts end up with long import lists that every new topic has to be added to, and any misspelt name is accepted.
- **Enable options kept, set per host.** Rejected: with a few kinds of machine, a switch per topic is a second place to forget. A host can still opt out of something by moving it from a profile to a feature.

## Consequences

- Adding a topic is one new file. Moving, renaming or splitting a file needs no other edit.
- Whether a host has something is answered by which profile or feature the module names, not by a list in a profile file. `nix eval .#nixosConfigurations.<host>.config.<option>` shows the result for a host.
- There is no per-host opt-out of a profile's content. It becomes a feature when hosts start to differ.
- List-typed options merge in file path order. Renaming a file can reorder a package list and change a derivation hash without changing the system. The few options where order matters must say so with `lib.mkBefore`, `lib.mkAfter` or `lib.mkOrder`.
- Inside a `nixos` or `home` module, `config` is that module's configuration, so values of the top-level configuration are bound in a `let` before entering it.
- A machine can carry configuration that never reaches the repository in one file of its own, because definitions of the same name merge. See "Host-Local Additions" in `docs/operations.md`.
- Feature and host names are open sets. A host that picks no profile is rejected, which catches a misspelt host name in a file that extends a host. A misspelt feature name in a second file that extends a feature is not caught: it defines a feature nobody picks.
- The `lib` flake output is gone with the helpers it published. Nothing in this repository used it from outside.
- The restructure itself changed no host beyond the order of package lists and of independent Hyprland keybindings, and the path Neovim's helper prompts print for their own module.
