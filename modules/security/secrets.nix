{
  config,
  inputs,
  ...
}: let
  inherit (config.meta) flakeDir username;

  # The age key lives beside the encrypted files, outside version control
  ageKeyFile = "${flakeDir}/secrets/keys.asc";
in {
  profiles.base.nixos = {pkgs, ...}: {
    imports = [inputs.sops-nix.nixosModules.sops];

    # --- System Packages ---
    environment.systemPackages = [pkgs.sops];

    # --- Sops Secret Decryption ---
    sops = {
      age.keyFile = ageKeyFile;

      secrets.openai_api_key = {
        sopsFile = ../../secrets/openai_api_key.yaml;
        mode = "0440";
        owner = username;
        group = "users";
      };

      secrets.context7_api_key = {
        sopsFile = ../../secrets/context7_api_key.yaml;
        mode = "0440";
        owner = username;
        group = "users";
      };
    };
  };

  # --- Key Location for the Sops CLI ---
  profiles.base.home = {config, ...}: {
    home.file.".config/sops/age/keys.txt".source =
      config.lib.file.mkOutOfStoreSymlink ageKeyFile;
  };
}
