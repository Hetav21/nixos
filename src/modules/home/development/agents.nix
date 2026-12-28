{
  extraLib,
  lib,
  pkgs,
  config,
  ...
} @ args:
extraLib.modules.mkModule args {
  name = "home.development.agents";
  hasCli = true;
  hasGui = false;
  cliConfig = {
    # --- Stylix & Aliases ---
    stylix.targets.opencode.enable = false;

    home.shellAliases = {
      oc = "${lib.getExe pkgs.opencode}";
      oc2 = "${lib.getExe pkgs.opencode2}";
      ag = "${lib.getExe pkgs.antigravity-cli}";
      cc = "${lib.getExe pkgs.claude-code}";
      ocr = "${lib.getExe pkgs.open-code-review}";
    };

    # --- Packages & Environment ---
    # Codex and Antigravity stay plain packages: their Home Manager modules would make
    # ~/.codex/config.toml and ~/.gemini/config/mcp_config.json read-only, so agent-mcp merges into them instead
    home.packages = [
      # Wrapped to launch a Nix-built browser, so it never falls back to a downloaded one
      pkgs.agent-browser
      pkgs.antigravity-cli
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
        settings = lib.importJSON (extraLib.paths.dotfile ".config/opencode/opencode.json");
      };

      # --- Claude Code ---
      claude-code = {
        enable = true;
        package = pkgs.claude-code;
      };

      # --- Shared MCP Servers ---
      # One canonical mcp.json rendered for Claude Code, OpenCode, Codex and Antigravity;
      # projects get the same via `agent-mcp sync`
      agent-mcp = {
        enable = true;
        targets = {
          claude = true;
          opencode = true;
          codex = true;
          antigravity = true;
        };
        file = extraLib.paths.dotfile ".config/mcp/mcp.json";
      };

      # --- Agent Skills ---
      agent-skills = {
        enable = true;
        targets = {
          agents = true;
          claude = true;
          codex = true;
          gemini = true;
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
          (pkgs.writeTextDir "agent-desktop/SKILL.md" (builtins.readFile (extraLib.paths.dotfile ".agents/skills/agent-desktop/SKILL.md")))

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
    home.file = lib.mkMerge [
      {
        ".config/opencode/antigravity.json".source = extraLib.paths.dotfile ".config/opencode/antigravity.json";
        ".config/opencode/command".source = extraLib.paths.dotfile ".config/opencode/command";
      }
    ];
  };
}
