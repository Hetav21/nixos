{
  hosts.nixworkbook = {
    profiles = ["base" "wsl"];

    nixos = {
      nixpkgs.hostPlatform = "x86_64-linux";

      # --- Nix Build Configuration ---
      nix.settings = {
        max-jobs = 2;
        cores = 4;
      };

      # --- State Version ---
      system.stateVersion = "24.11";
    };

    home = {lib, ...}: {
      # --- Git Identity ---
      # The work name and email come from local.nix. Left empty, Git refuses to
      # commit instead of using the personal identity.
      identity = {
        name = lib.mkDefault "";
        email = lib.mkDefault "";
        sshKey = "~/.ssh/id_work";
      };

      # --- State Version ---
      home.stateVersion = "25.11";
    };
  };
}
