# WSL Platform Integration
#
# What a host needs in order to run under the Windows Subsystem for Linux.
#
# alacritty.wsl.toml beside this file is the Windows-side terminal profile that
# opens this distribution. Nothing installs it; copy it to Windows by hand.
{
  config,
  inputs,
  ...
}: let
  inherit (config.meta) username;
in {
  profiles.wsl.nixos = {
    lib,
    pkgs,
    ...
  }: let
    # --- WSL Nushell Compatibility Wrapper ---
    wslNushellCompat =
      (pkgs.writeShellScriptBin "wsl-nushell-compat" ''
        # WSL/IDE compatibility wrapper for nushell on NixOS-WSL
        # Interactive sessions → nushell, everything else → bash
        #
        # When WSL or an IDE runs: wsl.exe --distribution NixOS -- bash -c '...'
        # the user's login shell receives: bash -c '...'
        # This wrapper intercepts that and routes to real bash.

        if [ "$#" -eq 0 ]; then
          # No arguments: interactive login → launch nushell
          exec ${lib.getExe pkgs.nushell}
        fi

        case "$1" in
          bash)
            shift
            exec ${lib.getExe pkgs.bashInteractive} "$@"
            ;;
          sh)
            shift
            exec ${lib.getExe' pkgs.bashInteractive "sh"} "$@"
            ;;
          -*)
            # Flags like -c, -l, -i, --login, etc → bash
            exec ${lib.getExe pkgs.bashInteractive} "$@"
            ;;
          *)
            # Positional command like 'bash -c ...' or 'sh -c ...'
            # Pass everything through bash
            exec ${lib.getExe pkgs.bashInteractive} -lc "$*"
            ;;
        esac
      '').overrideAttrs (old: {
        passthru =
          (old.passthru or {})
          // {
            shellPath = "/bin/wsl-nushell-compat";
          };
      });
  in {
    imports = [inputs.nixos-wsl.nixosModules.default];

    # --- NixOS WSL Configuration ---
    wsl = {
      enable = true;
      defaultUser = username;
      wrapBinSh = true;
      extraBin = [
        # Coreutils for remote server compatibility
        {src = "${lib.getExe' pkgs.coreutils "uname"}";}
        {src = "${lib.getExe' pkgs.coreutils "mkdir"}";}
        {src = "${lib.getExe' pkgs.coreutils "cp"}";}
        {src = "${lib.getExe' pkgs.coreutils "cat"}";}
        {src = "${lib.getExe' pkgs.coreutils "ls"}";}
        {src = "${lib.getExe' pkgs.coreutils "rm"}";}
        {src = "${lib.getExe' pkgs.coreutils "mv"}";}
        {src = "${lib.getExe' pkgs.coreutils "chmod"}";}
        {src = "${lib.getExe' pkgs.coreutils "env"}";}
        {src = "${lib.getExe' pkgs.coreutils "dirname"}";}
        {src = "${lib.getExe' pkgs.coreutils "readlink"}";}
        {src = "${lib.getExe' pkgs.coreutils "wc"}";}
        {src = "${lib.getExe' pkgs.coreutils "head"}";}
        {src = "${lib.getExe' pkgs.coreutils "tail"}";}
        {src = "${lib.getExe' pkgs.coreutils "tr"}";}
        # Additional CLI tools
        {src = "${lib.getExe pkgs.gnused}";}
        {src = "${lib.getExe pkgs.gnugrep}";}
        {src = "${lib.getExe pkgs.gnutar}";}
        {src = "${lib.getExe pkgs.gzip}";}
        {src = "${lib.getExe pkgs.findutils}";}
        {src = "${lib.getExe pkgs.wget}";}
        {src = "${lib.getExe pkgs.curl}";}
      ];
      # Re-register WSLInterop to allow executing Windows .exe binaries alongside other binfmt registrations
      interop.register = true;
      docker-desktop.enable = true;
    };

    # --- Storage & Maintenance ---
    services.fstrim.enable = true;
    # systemd counts WSL as a container, where the packaged units refuse to run.
    # Their command also misses the Linux disk when fstab lists only Windows
    # drives, so trim / by name. Mounting it with discard does not free everything.
    systemd.timers.fstrim.unitConfig.ConditionVirtualization = "";
    systemd.services.fstrim = {
      unitConfig.ConditionVirtualization = "";
      # The empty entry clears the packaged command
      serviceConfig.ExecStart = ["" "${lib.getExe' pkgs.util-linux "fstrim"} --verbose /"];
    };
    systemd.tmpfiles.rules = [
      "e /tmp - - - 10d"
    ];

    # --- Headless DBus & User Services ---
    users.users.${username} = {
      linger = true;
      # Replaces the plain shell of the base profile
      shell = lib.mkForce wslNushellCompat;
    };
    systemd.user.services.dbus.wantedBy = ["default.target"];
    environment.systemPackages = [pkgs.dbus];

    # TODO: Investigate removing `systemd.services."user@1000"` override.
    # Issue: `linger = true` already instructs systemd to launch `user@<uid>.service` at boot.
    # Explicitly targeting "user@1000" is redundant and hardcodes UID 1000 (which may break if UID changes).
    # Verify whether headless D-Bus and IDE/remote sessions start reliably under WSL with just `linger = true`
    # and `systemd.user.services.dbus.wantedBy = ["default.target"]`.
    systemd.services."user@1000" = {
      wantedBy = ["multi-user.target"];
      overrideStrategy = "asDropin";
    };

    # --- Power & Sleep ---
    systemd.sleep.settings.Sleep = {
      AllowSuspend = "no";
      AllowHibernation = "no";
      AllowHybridSleep = "no";
      AllowSuspendThenHibernate = "no";
    };

    systemd.targets = {
      sleep.enable = false;
      suspend.enable = false;
      hibernate.enable = false;
      hybrid-sleep.enable = false;
      suspend-then-hibernate.enable = false;
    };
  };

  # Theming writes desktop settings to dconf by default. Without the system's
  # dconf D-Bus service, loading them aborts Home Manager activation.
  profiles.wsl.home.dconf.enable = false;
}
