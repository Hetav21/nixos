{
  profiles.desktop.nixos = {
    lib,
    pkgs,
    ...
  }: {
    # --- Sound Server ---
    services = {
      pulseaudio.enable = false;
      pipewire = {
        enable = true;
        alsa = {
          enable = true;
          support32Bit = true;
        };
        pulse.enable = true;
        wireplumber.enable = true;
      };
    };

    # Lets the sound server run with realtime priority
    security.rtkit.enable = true;

    # --- Mixer & Control Tools ---
    environment.systemPackages = [
      pkgs.alsa-utils
      pkgs.pulseaudio
      pkgs.pavucontrol
      # The media keys bound in the compositor call this
      pkgs.playerctl
    ];

    # --- User Background Services ---
    systemd.user.services = {
      mute-on-boot = {
        enable = true;
        description = "Mutes microphone on boot";
        wantedBy = ["default.target"];
        serviceConfig = {
          Type = "simple";
          ExecStart = "${lib.getExe' pkgs.pulseaudio "pactl"} set-source-mute @DEFAULT_SOURCE@ 1";
          Restart = "on-failure";
          RestartSec = "10s";
        };
      };
    };
  };
}
