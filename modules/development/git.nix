let
  # Who commits, and with which SSH key. Hosts fill in the keys, and may add a
  # second identity for repositories under ~/work/.
  identityOptions = {lib, ...}: let
    inherit (lib) mkOption types;
  in {
    options.identities = {
      personal = {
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

      work = mkOption {
        type = types.nullOr (types.submodule {
          options = {
            name = mkOption {
              type = types.str;
              default = "";
              description = "Name on commits under ~/work/.";
            };
            email = mkOption {
              type = types.str;
              default = "";
              description = "Email on commits under ~/work/.";
            };
            sshKey = mkOption {
              type = types.str;
              default = "";
              description = "Private key Git connects with under ~/work/. Empty keeps the personal key.";
            };
          };
        });
        default = null;
        description = "Identity for repositories under ~/work/. Null gives them the personal identity.";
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
    inherit (config.identities) personal work;
  in {
    imports = [identityOptions];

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
            inherit (personal) name email;
          };
        };
        lfs.enable = true;
        lfs.package = pkgs.git-lfs;
        includes =
          [
            # Base config (always included)
            {path = "${./git/config}";}
            # Default: use personal SSH key for all repos
            {
              contents.core.sshCommand = "ssh -i ${personal.sshKey} -o IdentitiesOnly=yes";
            }
          ]
          # Work directory: use the work identity and SSH key, on hosts that declare one
          ++ lib.optionals (work != null) [
            {
              condition = "gitdir:~/work/";
              contents =
                {
                  user.name = work.name;
                  user.email = work.email;
                }
                // lib.optionalAttrs (work.sshKey != "") {
                  core.sshCommand = "ssh -i ${work.sshKey} -o IdentitiesOnly=yes";
                };
            }
          ];
      };

      # --- Jujutsu VCS ---
      jujutsu = {
        enable = true;
        package = pkgs.jujutsu;
        settings = {
          user = {
            inherit (personal) name email;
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
