{
  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Authentication Agent ---
    # The package ships a user unit but leaves starting it to the session
    environment.systemPackages = [pkgs.hyprpolkitagent];
    systemd.packages = [pkgs.hyprpolkitagent];
    systemd.user.services.hyprpolkitagent.wantedBy = ["graphical-session.target"];

    # --- Polkit Rules ---
    security.polkit = {
      enable = true;
      # pkexec refuses to run without its setuid wrapper, which NixOS no longer
      # installs by default.
      enablePkexecWrapper = true;
      extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (
            subject.isInGroup("users")
              && (
                action.id == "org.freedesktop.login1.reboot" ||
                action.id == "org.freedesktop.login1.reboot-multiple-sessions" ||
                action.id == "org.freedesktop.login1.power-off" ||
                action.id == "org.freedesktop.login1.power-off-multiple-sessions"
              )
            )
          {
            return polkit.Result.YES;
          }
        })
      '';
    };
  };
}
