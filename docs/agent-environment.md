# Agent Environment Configuration

AI agent tooling (Claude Code, Codex, OpenCode, Antigravity) is configured in `modules/ai/agents.nix`. Shared agent resources are managed declaratively across agent skill directories via the external [nix-skills](https://github.com/Hetav21/nix-skills) flake, imported as `inputs.nix-skills.homeManagerModules.default` by that same module.

**Source of truth:** `modules/ai/agents.nix` — the single site wiring agent packages, resources, OpenCode, MCP, and Claude settings. Read it for the current entries; this doc describes the mechanism only.

## Directory Structure & Agent Targets

When `programs.agent-skills` is active, skills and agent resources are synchronized across their respective agent locations:

| Path                  | Agent Target                  | Description                            |
| --------------------- | ----------------------------- | -------------------------------------- |
| `~/.agents/commands/` | OpenCode / Universal (`agents`) | Custom slash commands (`/<cmd>`)       |
| `~/.agents/skills/`   | OpenCode / Universal (`agents`) | Skill definitions (`<skill>/SKILL.md`) |
| `~/.agents/agents/`   | OpenCode / Universal (`agents`) | Agent definitions (`<agent>.md`)       |
| `~/.agents/hooks/`    | OpenCode / Universal (`agents`) | Hooks configuration                    |
| `~/.claude/skills/`   | Claude Code (`claude`)        | Skill definitions (`<skill>/SKILL.md`) |
| `~/.codex/skills/`    | OpenAI Codex (`codex`)        | Skill definitions (`<skill>/SKILL.md`) |
| `~/.gemini/skills/`   | Antigravity (`gemini`), with its feature | Skill definitions (`<skill>/SKILL.md`) |

Under `~/.claude/` only `skills/` is managed; MCP servers are merged into the user scope of `~/.claude.json` at activation. Everything else there is Claude Code's mutable state. Privacy switches live outside it, in `/etc/claude-code/managed-settings.json`, which overrides user and project settings; a host adds its own in `managed-settings.d/`.

## Adding Skills

Skills are declared declaratively via `programs.agent-skills` in `modules/ai/agents.nix`. Each entry can be a direct package (auto-discovered and flattened) or a filtered spec:

```nix
programs.agent-skills = {
  enable = true;
  targets = {
    agents = true;  # ~/.agents/skills
    claude = true;  # ~/.claude/skills
    codex = true;   # ~/.codex/skills
    gemini = true;  # ~/.gemini/skills & ~/.gemini/antigravity-cli/skills
  };
  skills = [
    # 1. Direct package: recursively discovers and flattens SKILL.md
    pkgs.custom.agent-sources.emilkowalski-skills

    # 2. Filtered source with excludes
    {
      source = pkgs.custom.agent-sources.mattpocock-skills;
      excludes = [ "deprecated" "in-progress" ];
    }

    # 3. Filtered source with cherry-picked includes
    {
      source = pkgs.custom.agent-sources.anthropic-skills;
      includes = [ "docx" "pdf" "pptx" "xlsx" ];
    }
  ];
};
```

Workflow for a new upstream source:

1. Add the source definition into `pkgs/agent-sources/default.nix` (using `builtins.fetchTree` with pinned commit `rev` and `narHash`).
2. Wrap it using `mkAgentResource` so it is exposed as `pkgs.custom.agent-sources.<source-name>`.
3. Reference it in `programs.agent-skills.skills` in `agents.nix` directly as a package or as a filtered source spec (`{ source, includes, excludes }`).

## nix-skills Library Functions

Provided by the `nix-skills` flake input:

- **`mkEnvironment pkgs { inputs, agents, skills, commands, hooks, targets }`**: Evaluates sources and builds the `home.file` attribute mapping across target directories (`.agents`, `.claude/skills`, `.codex/skills`, `.gemini/skills`).
- **`extract pkgs src "path" { includes = [...]; excludes = [...]; }`**: Extracts a subdirectory from a source package, optionally filtering entries.
- **`flattenSkills pkgs src`**: Recursively finds `SKILL.md` files and flattens directory structures into single-depth folders based on skill folder basenames.
- **`programs.agent-mcp`** and **`mcp.*`**: render one canonical `mcp.json` for Claude Code, OpenCode, Codex and Antigravity (see [MCP](#other-managed-pieces-agentsnix) below).

## Other Managed Pieces (`agents.nix`)

- **Packages**: AI agent CLIs (e.g. `claude-code`, `coderabbit-cli`, `antigravity-cli`, `t3code`) are overlaid directly onto `pkgs` via `llm-agents` and `t3code` overlays (binary-cached from `cache.numtide.com`).
- **Antigravity**: everything for it is the `antigravity` feature: the CLI (`agy`), the `ag` alias, the Neovim sidekick, and the nix-skills targets for its skills (`gemini`) and MCP servers (`antigravity`). A host that does not list the feature gets none of it, and dropping the feature from a host removes the MCP servers it had merged at the next switch.
- **OpenCode**: OpenCode 2 only, installed by `programs.opencode` with model settings configured in `.config/opencode/opencode.json`.
  - Commands: the package ships `opencode`, and `opencode2` is only a shell alias for it, so scripts and services must start `opencode`. `pkgs.opencode2` is the same program packaged under the other name; nothing here installs it, but it stays overlaid for host-local files that need the command.
  - Config format: `opencode.json` and the MCP servers rendered into it use the version 1 key names (`agent`, `small_model`, `autoupdate`), which OpenCode 2 converts when it loads them. Terminal settings belong in `programs.opencode.cli`; OpenCode 2 ignores `programs.opencode.tui`.
  - Check what it loaded with `opencode debug config --standalone`.
- **MCP**: one canonical `mcp.json` is the only place MCP servers are written; `programs.agent-mcp` (nix-skills) renders it into each agent's own format and location. The format, where each agent's copy lands, and how `{env:VAR}` references are translated are documented in the [nix-skills `AGENTS.md`](https://github.com/Hetav21/nix-skills/blob/main/AGENTS.md#mcp-servers-programsagent-mcp).
  - **Global**: `modules/ai/mcp/mcp.json`, passed as `programs.agent-mcp.file`. nix-skills runs `npx`/`bunx`/`uvx` commands from the Nix store, so GUI-launched agents don't depend on `PATH`.
  - **Per project**: put an `mcp.json` (same format) at the project root and run `agent-mcp sync`. It writes `.mcp.json`, `opencode.json` (`mcp` key only), `.codex/config.toml` (`mcp_servers` only) and `.agents/mcp_config.json`.
  - Gotcha: only OpenCode understands `{env:VAR}`; Claude Code gets `${VAR}` and Codex its env-forwarding keys, and a server an agent can't express is skipped for that agent with an evaluation warning. Antigravity can't send env-based headers at all.

## Native Runtime Support

Prebuilt native code gets its libraries from Nix centrally — never from a global `LD_LIBRARY_PATH`, per-project dev shells, or patched downloads.

**Source of truth:** `modules/ai/agents.nix` (agent packages) and `modules/core/nix-ld.nix` (compatibility libraries for downloaded binaries).

- **Desktop automation CLI**: `agent-desktop` drives native apps through the OS accessibility tree. It is a CLI and not an MCP server because the server fixes `--headed` at startup, and neither setting covers everything on native Wayland windows: with it, element clicks are refused (`display_mapping`); without it, typing in web text fields is refused. The skill in `modules/ai/skills/agent-desktop` tells agents which to use per command, and lets them use the real mouse and keyboard. Linux desktop hosts install the `llm-agents` build and use AT-SPI, both set for the desktop profile in `modules/ai/agents.nix`; apps started before the switch must be restarted to appear. Hyprland gotchas: use `hyprctl` to focus, move or resize windows, and `press --app` can fail on native Wayland windows where an untargeted `press` works. WSL hosts install a wrapper of the same name that runs the Windows build over WSL interop (the WSL profile in `modules/ai/agents.nix`), because a Linux process can't see Windows windows. That build is pinned in `pkgs/agent-desktop-windows` and nothing is installed on Windows; flake updates don't bump it, so update its version and hash by hand. Smart App Control blocks the unsigned binary, so it must be off on Windows 11. It only works when the agent was started from the signed-in Windows user's session, not over SSH or from a Windows service.
- **Browser automation CLI**: `agent-browser` comes directly from `pkgs.agent-browser` (overlaid from `llm-agents`), whose package wraps it to launch its own Nix-built Chromium, so it never downloads Chrome. The wrapper forces `AGENT_BROWSER_EXECUTABLE_PATH`, so only `--executable-path` overrides it; an inherited environment value or a config-file `executablePath` is ignored.
- **T3 Code preview browser**: T3 always runs its own pinned download from `~/.t3/tools/chrome-headless-shell/` and has no option to use a Nix-built browser, so it runs through nix-ld. The library set is the NixOS base set plus T3's required list in `nix-ld.nix`. Gotcha: `ldd` ignores nix-ld and only sees `LD_LIBRARY_PATH`, so check with `LD_LIBRARY_PATH=/run/current-system/sw/share/nix-ld/lib ldd <binary>`, then confirm by actually launching the binary.
- **Native Node addons in MCP servers**: Nix-built Node and Bun don't use nix-ld, so an npm addon that needs a library outside its own `RUNPATH` fails with `ERR_DLOPEN_FAILED`. Fix it in the project that registers the server (e.g. pin a version without the addon) rather than adding library paths here.
