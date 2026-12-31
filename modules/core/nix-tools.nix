{inputs, ...}: {
  # Prebuilt nix-index database, so the package index never has to be built locally
  profiles.base.nixos.imports = [inputs.nix-index-database.nixosModules.nix-index];

  profiles.base.home = {pkgs, ...}: {
    imports = [inputs.nix-index-database.homeModules.nix-index];

    # --- Packages & Tools ---
    home.packages = [
      pkgs.alejandra
      pkgs.nixd
      pkgs.nil
    ];

    # --- Nix Index & Database ---
    programs.nix-index = {
      enable = true;
      enableNushellIntegration = false;
      enableFishIntegration = true;
    };
    programs.nix-index-database.comma.enable = true;
  };
}
