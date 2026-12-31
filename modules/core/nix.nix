{config, ...}: let
  inherit (config.meta) flakeDir username;
in {
  profiles.base.nixos = {pkgs, ...}: {
    # --- System Packages ---
    environment.systemPackages = [
      pkgs.just
    ];

    # --- NH (Nix Helper) ---
    programs.nh = {
      enable = true;
      package = pkgs.nh;
      flake = flakeDir;
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep 5 --keep-since 3d --no-direnv";
      };
    };

    # --- Environment Variables ---
    environment.variables = {
      EDITOR = "nvim";
      VISUAL = "zeditor";
    };

    # --- Nix Daemon Settings ---
    nix = {
      settings = {
        trusted-users = ["root" username];
        auto-optimise-store = true;
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        stalled-download-timeout = 99999999;
      };

      registry.templates = {
        from = {
          id = "templates";
          type = "indirect";
        };
        to = {
          type = "path";
          path = flakeDir;
        };
      };

      optimise = {
        automatic = true;
        dates = ["weekly"];
      };
    };
  };
}
