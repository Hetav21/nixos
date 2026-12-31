{
  profiles.desktop.home = {
    lib,
    pkgs,
    ...
  }: let
    # Replaces every placeholder found in the strings and attribute names of a value
    substitute = replacements: let
      keys = builtins.attrNames replacements;
      vals = builtins.attrValues replacements;
      substituteStr = s:
        if builtins.isString s
        then builtins.replaceStrings keys vals s
        else s;
      process = v:
        if builtins.isAttrs v
        then lib.mapAttrs' (name: value: lib.nameValuePair (substituteStr name) (process value)) v
        else if builtins.isList v
        then map process v
        else substituteStr v;
    in
      process;
  in {
    # --- Standalone GUI Editors ---
    home.packages = [
      pkgs.px0
      pkgs.t3code
    ];

    home.shellAliases = {
      t3code = "SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt t3code-desktop";
    };

    programs = {
      # --- VS Code ---
      vscode = {
        enable = true;
        package = pkgs.vscode;
      };

      # --- Zed Editor ---
      zed-editor = {
        enable = true;
        package = pkgs.zed-editor;
        installRemoteServer = true;
        extraPackages = [pkgs.alejandra];
        extensions = [
          "nix"
          "CSV"
          "HTML"
          "TOML"
          "LOG"
          "SQL"
          "Prisma"
          "Git Firefly"
          "Dockerfile"
          "Docker Compose"
          "GraphQL"
          "Python LSP"
          "Basher"
          "Hyprlang"
        ];
        userSettings = substitute {
          "@nodePath@" = lib.getExe pkgs.nodejs;
          "@npmPath@" = lib.getExe' pkgs.nodejs "npm";
          "@clangdPath@" = lib.getExe' pkgs.clang-tools "clangd";
        } (lib.importJSON ./zed/settings.json);
      };
    };
  };

  # Tools that prefer a graphical editor get one where it is installed
  profiles.desktop.nixos.environment.variables.VISUAL = "zeditor";
}
