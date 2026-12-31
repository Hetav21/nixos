# Primary user account and the base of its Home Manager environment.
{config, ...}: let
  inherit (config.meta) username;
in {
  profiles.base = {
    nixos = {
      config,
      pkgs,
      ...
    }: {
      users.users.${username} = {
        isNormalUser = true;
        description = "Normal User";
        shell = pkgs.nushell;
        ignoreShellProgramCheck = true;
        extraGroups = ["wheel"];
      };

      # Lists the login shell in /etc/shells, under the same update-proof path
      # the account uses. pkexec refuses to run when SHELL is not listed there.
      environment.shells = [config.users.users.${username}.shell];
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
