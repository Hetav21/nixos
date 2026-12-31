# NixOS Configuration

[![CI](https://github.com/Hetav21/nixos/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Hetav21/nixos/actions/workflows/ci.yml)
[![CodeRabbit Reviews](https://img.shields.io/badge/CodeRabbit-Review-ff5a00?logo=coderabbit)](https://coderabbit.ai)

A NixOS flake for several machines, a desktop laptop and WSL hosts, with Home Manager, Stylix theming and a declarative AI agent toolchain.

## Layout

Every file under `modules/` is a [flake-parts](https://flake.parts) module covering one topic, and all of them are imported automatically. A file attaches its configuration to a profile (shared by a kind of machine), a feature (opt-in) or a host, and keeps the NixOS and Home Manager halves of a topic together. See [docs/code-style.md](docs/code-style.md) for the rules and [docs/project-context.md](docs/project-context.md) for a map of the repository.

## Installation (Quick Overview)

1. **Clone the repo to `/etc/nixos`**, where the configuration expects to live. A fresh install already has files there, so move them aside first.
   ```bash
   sudo mv /etc/nixos /etc/nixos.orig
   sudo git clone https://github.com/Hetav21/nixos.git /etc/nixos
   sudo chown -R "$USER" /etc/nixos
   cd /etc/nixos
   ```
2. **Build & switch**
   ```bash
   sudo nixos-rebuild switch --flake .#<host>
   ```
   Use `NIX_CONFIG="experimental-features = nix-command flakes"` on the first run if flakes are not globally enabled.

3. **Day-to-day commands** are `just` recipes; run `just` to list them, or see [docs/commands.md](docs/commands.md).

A new machine needs its own directory under `modules/hosts/`, with the hardware configuration from `nixos-generate-config`; [docs/operations.md](docs/operations.md#add-a-host) lists what else a host has to define. Secrets are decrypted with an age key that is not in the repository.

## Contributing

Feel free to open issues or submit pull requests if you find bugs or have suggestions for improvements.

## License

MIT License - See LICENSE file for details

## Acknowledgments

- [NixOS](https://nixos.org/) - The declarative Linux distribution
- [Home Manager](https://github.com/nix-community/home-manager) - User environment management
- [Stylix](https://github.com/danth/stylix) - System-wide theming
- [The Dendritic Pattern](https://github.com/mightyiam/dendritic) - Every file is a module of one top-level configuration
- [vasujain275/rudra](https://github.com/vasujain275/rudra) - Dotfiles for this configuration
- NixOS community for excellent documentation and support

## Resources

- [NixOS Manual](https://nixos.org/manual/nixos/stable/)
- [Nix Pills](https://nixos.org/guides/nix-pills/)
- [NixOS & Flakes Book](https://github.com/ryan4yin/nixos-and-flakes-book)
- [Home Manager Manual](https://nix-community.github.io/home-manager/)
