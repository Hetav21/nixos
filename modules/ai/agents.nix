{inputs, ...}: {
  profiles.base.home = {
    lib,
    pkgs,
    ...
  }: {
    imports = [inputs.nix-skills.homeManagerModules.default];

    # --- Stylix & Aliases ---
    stylix.targets.opencode.enable = false;

    home.shellAliases = {
      oc = "${lib.getExe pkgs.opencode}";
      oc2 = "${lib.getExe pkgs.opencode2}";
      cc = "${lib.getExe pkgs.claude-code}";
      ocr = "${lib.getExe pkgs.open-code-review}";
    };

    # --- Packages & Environment ---
    # Codex stays a plain package: its Home Manager module would make
    # ~/.codex/config.toml read-only, so agent-mcp merges into it instead
    home.packages = [
      # Wrapped to launch a Nix-built browser, so it never falls back to a downloaded one
      pkgs.agent-browser
      pkgs.opencode
      pkgs.opencode2
      pkgs.open-code-review
    ];

    # Enable Claude Code auto mode
    home.sessionVariables = {
      CLAUDE_CODE_ENABLE_AUTO_MODE = "1";
    };

    programs = {
      # --- OpenCode & MCP ---
      opencode = {
        enable = true;
        package = pkgs.opencode;
        settings = lib.importJSON ./opencode/opencode.json;
      };

      # --- Claude Code ---
      claude-code = {
        enable = true;
        package = pkgs.claude-code;
      };

      # --- Shared MCP Servers ---
      # One canonical mcp.json rendered for every agent a target is on for;
      # projects get the same via `agent-mcp sync`
      agent-mcp = {
        enable = true;
        targets = {
          claude = true;
          opencode = true;
          codex = true;
        };
        file = ./mcp/mcp.json;
      };

      # --- Agent Skills ---
      agent-skills = {
        enable = true;
        targets = {
          agents = true;
          claude = true;
          codex = true;
        };
        skills = [
          # Anthropic reference skills
          {
            source = pkgs.custom.agent-sources.anthropic-skills;
            includes = [
              "docx"
              "pdf"
              "pptx"
              "xlsx"
              "skill-creator"
            ];
          }

          # Vercel official agent tools
          pkgs.custom.agent-sources.agent-browser
          pkgs.custom.agent-sources.vercel-skills
          pkgs.custom.agent-sources.reclaude

          # Desktop automation, written here to allow --headed where it is needed
          (pkgs.writeTextDir "agent-desktop/SKILL.md" (builtins.readFile ./skills/agent-desktop/SKILL.md))

          # Emil Kowalski UI & animation skills (auto-discovered & flattened)
          pkgs.custom.agent-sources.emilkowalski-skills

          # Matt Pocock engineering & productivity skills
          {
            source = pkgs.custom.agent-sources.mattpocock-skills;
            excludes = [
              "deprecated"
              "in-progress"
            ];
          }

          # Open Code Review official skills
          {
            source = pkgs.custom.agent-sources.open-code-review;
          }
        ];
      };
    };

    # --- Activation Hooks ---
    # Fix for opencode-google-antigravity-auth plugin: symlink @opencode-ai/plugin from config to cache
    home.activation.linkOpencodePlugin = lib.hm.dag.entryAfter ["writeBoundary"] ''
      $DRY_RUN_CMD mkdir -p ~/.cache/opencode/node_modules/@opencode-ai
      $DRY_RUN_CMD ln -sf ~/.config/opencode/node_modules/@opencode-ai/plugin ~/.cache/opencode/node_modules/@opencode-ai/plugin
    '';

    # --- Dotfiles ---
    home.file = {
      ".config/opencode/antigravity.json".source = ./opencode/antigravity.json;
      ".config/opencode/command".source = ./opencode/command;
    };
  };

  # --- Antigravity ---
  # The package stays plain and agent-mcp merges into ~/.gemini/config/mcp_config.json,
  # which its Home Manager module would make read-only
  features.antigravity.home = {
    lib,
    pkgs,
    ...
  }: {
    home.shellAliases.ag = "${lib.getExe pkgs.antigravity-cli}";
    home.packages = [pkgs.antigravity-cli];

    programs = {
      agent-mcp.targets.antigravity = true;
      agent-skills.targets.gemini = true;
    };
  };

  # --- Claude Code Privacy ---
  # Managed settings outrank every other scope and also reach Agent SDK sessions,
  # while ~/.claude/settings.json stays writable
  profiles.base.nixos.environment.etc."claude-code/managed-settings.json".text = builtins.toJSON {
    # Separate switches, as the blanket one would turn artifacts off on every host
    env = {
      DISABLE_ERROR_REPORTING = "1";
      DISABLE_FEEDBACK_COMMAND = "1";
    };
  };

  # Merged over the settings above; the other hosts keep the claude.ai features
  hosts.nixbook.nixos.environment.etc."claude-code/managed-settings.d/nixbook.json".text = builtins.toJSON {
    # Also telemetry, which the other hosts keep as reading cloud sessions needs it
    env.CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1";
    # Would publish session output to claude.ai
    enableArtifact = false;
    disableClaudeAiConnectors = true;
    # Would store the session transcript on Anthropic's servers
    disableRemoteControl = true;
    syncClaudeAiSkills = false;
    syncClaudeAiPlugins = false;
    # Reaches the account's cloud sessions; not covered by the connectors switch
    deniedMcpServers = [{serverName = "claude-code-remote";}];
    # Runs scheduled agents in the cloud, where their transcripts are stored
    permissions.deny = ["RemoteTrigger"];
  };

  # --- Desktop Automation ---
  # WSL hosts install the Windows build under the same command name
  profiles.desktop.home = {pkgs, ...}: {
    home.packages = [pkgs.agent-desktop];
  };

  # agent-desktop reads and drives apps over AT-SPI
  profiles.desktop.nixos.services.gnome.at-spi2-core.enable = true;

  profiles.wsl.home = {pkgs, ...}: {
    home.packages = [
      # Drives the Windows desktop, as the Linux build would only see WSLg windows
      pkgs.custom.agent-desktop-windows
    ];
  };
}
