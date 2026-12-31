{
  hosts.nixwslbook = {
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

    home = {
      # --- Git Identities ---
      identities = {
        personal.sshKey = "~/.ssh/id_personal";
        work.sshKey = "~/.ssh/id_work";
      };

      # --- State Version ---
      home.stateVersion = "25.11";
    };
  };
}
