# Package index with a prebuilt database, so it never has to be built locally.
{inputs, ...}: {
  profiles.base.nixos.imports = [inputs.nix-index-database.nixosModules.nix-index];

  profiles.base.home = {
    imports = [inputs.nix-index-database.homeModules.nix-index];

    programs.nix-index = {
      enable = true;
      enableNushellIntegration = false;
      enableFishIntegration = true;
    };
    programs.nix-index-database.comma.enable = true;
  };
}
