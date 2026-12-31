# Primary user account and the base of its Home Manager environment.
{config, ...}: let
  inherit (config.meta) username;
in {
  profiles.base = {
    nixos = {pkgs, ...}: {
      users.users.${username} = {
        isNormalUser = true;
        description = "Normal User";
        shell = pkgs.nushell;
        ignoreShellProgramCheck = true;
        extraGroups = ["wheel"];
      };
    };

    home = {
      home = {
        inherit username;
        homeDirectory = "/home/${username}";
        sessionPath = ["$HOME/.local/bin"];
      };

      programs.home-manager.enable = true;
    };
  };
}
