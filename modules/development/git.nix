let
  # Who commits, and with which SSH key. One identity per host, used everywhere.
  identityOptions = {lib, ...}: let
    inherit (lib) mkOption types;
  in {
    options.identity = {
      name = mkOption {
        type = types.str;
        default = "Hetav21";
        description = "Name on commits.";
      };
      email = mkOption {
        type = types.str;
        default = "shahhetav2106@gmail.com";
        description = "Email on commits.";
      };
      sshKey = mkOption {
        type = types.str;
        example = "~/.ssh/id_personal";
        description = "Private key Git connects with.";
      };
    };
  };
in {
  profiles.base.home = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (config) identity;
  in {
    imports = [identityOptions];

    # Git rejects an empty name, but commits with an empty email
    assertions = [
      {
        assertion = (identity.name == "") == (identity.email == "");
        message = "Set both identity.name and identity.email, or neither.";
      }
    ];

    # --- Packages & Aliases ---
    home.packages = [
      pkgs.custom.gitignore
      pkgs.lazygit
    ];

    home.shellAliases = {
      gs = "git status";
      gpush = "git push origin";
      gpull = "git pull origin";
      grestore = "git restore";
      lzg = "${lib.getExe pkgs.lazygit}";
      lzjj = "${lib.getExe pkgs.lazyjj}";
    };

    programs = {
      # --- Nushell Functions ---
      nushell.extraConfig = ''
        def "gac" [message: string] {
          git add .
          git commit -m $"($message)"
        }

        def "nu-complete gitignore-subcommands" [] {
          [
            { value: "copy", description: "Copy or append a gitignore template" }
            { value: "search", description: "Search available gitignore templates" }
            { value: "list", description: "List all available gitignore templates" }
            { value: "help", description: "Show help message" }
          ]
        }

        def "nu-complete gitignore-templates" [] {
          try {
            ^${lib.getExe pkgs.custom.gitignore} list | lines
          } catch {
            []
          }
        }

        # Search and copy .gitignore templates from github/gitignore
        def --env gi [
          subcommand?: string@"nu-complete gitignore-subcommands"
          template?: string@"nu-complete gitignore-templates"
        ] {
          let sub = ($subcommand | default "help")
          if $sub == "help" or $sub == "--help" or $sub == "-h" {
            ^${lib.getExe pkgs.custom.gitignore} help
          } else if ($template | is-empty) {
            ^${lib.getExe pkgs.custom.gitignore} $sub
          } else {
            ^${lib.getExe pkgs.custom.gitignore} $sub $template
          }
        }
      '';

      # --- Git & LFS ---
      git = {
        enable = true;
        package = pkgs.gitFull;
        settings = {
          user = {
            inherit (identity) name email;
          };
        };
        lfs.enable = true;
        lfs.package = pkgs.git-lfs;
        includes = [
          # Base config (always included)
          {path = "${./git/config}";}
          # Use the host's SSH key for all repos
          {
            contents.core.sshCommand = "ssh -i ${identity.sshKey} -o IdentitiesOnly=yes";
          }
        ];
      };

      # --- Jujutsu VCS ---
      jujutsu = {
        enable = true;
        package = pkgs.jujutsu;
        settings = {
          user = {
            inherit (identity) name email;
          };
        };
      };

      # --- Delta ---
      delta = {
        enable = true;
        enableGitIntegration = true;
        enableJujutsuIntegration = true;
        package = pkgs.delta;
        options = {
          navigate = true;
          light = false;
          side-by-side = true;
        };
      };
    };
  };
}
