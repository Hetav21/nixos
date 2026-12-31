{inputs, ...}: let
  # Stylix switches these on by default. Hosts without a graphical session keep
  # them off; the desktop profile switches them back on.
  guiTargets = enable: {
    gtk = {inherit enable;};
    qt = {inherit enable;};
    font-packages = {inherit enable;};
    fontconfig = {inherit enable;};
  };
in {
  profiles.base = {
    nixos = {lib, ...}: {
      imports = [inputs.stylix.nixosModules.stylix];

      stylix = {
        enable = true;
        autoEnable = true;
        polarity = "dark";

        base16Scheme = {
          base00 = "191724";
          base01 = "1f1d2e";
          base02 = "26233a";
          base03 = "6e6a86";
          base04 = "908caa";
          base05 = "e0def4";
          base06 = "e0def4";
          base07 = "524f67";
          base08 = "eb6f92";
          base09 = "f6c177";
          base0A = "ebbcba";
          base0B = "31748f";
          base0C = "9ccfd8";
          base0D = "c4a7e7";
          base0E = "f6c177";
          base0F = "524f67";
        };

        opacity = {
          applications = 1.0;
          desktop = 1.0;
          terminal = 0.8;
          popups = 0.7;
        };

        targets = guiTargets (lib.mkDefault false);
      };
    };

    home = {lib, ...}: {
      stylix.targets = guiTargets (lib.mkDefault false);
    };
  };

  profiles.desktop = {
    nixos.stylix.targets = guiTargets true;
    home.stylix.targets = guiTargets true;
  };
}
