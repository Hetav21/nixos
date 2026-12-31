# Packages that nixpkgs does not ship, taken from other flakes and from NUR.
{inputs, ...}: {
  flake.overlays.additions = _final: prev: let
    system = prev.stdenv.hostPlatform.system;
    heliumFlake = inputs.helium-flake.packages.${system};
    vicinaeExtensions = inputs.vicinae-extensions.packages.${system};
    hetav21Nur =
      (import inputs.nur {
        nurpkgs = prev;
        pkgs = prev;
      }).repos.hetav21;
  in {
    # --- Helium Browser Addition ---
    inherit
      (heliumFlake)
      helium
      ;

    # --- Vicinae Extensions Addition ---
    inherit vicinaeExtensions;

    # --- Personal Packages (from NUR) ---
    inherit
      (hetav21Nur)
      direnv-nvim
      open-code-review
      px0
      ;
  };
}
