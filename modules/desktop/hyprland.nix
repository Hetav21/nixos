{
  profiles.desktop.home = {
    lib,
    pkgs,
    ...
  }: let
    toggleTvDisplay = pkgs.writeShellScriptBin "toggle-tv-display" ''
      if ${lib.getExe' pkgs.hyprland "hyprctl"} monitors | ${lib.getExe pkgs.gnugrep} -q 'Monitor tv_out'; then
        if ${lib.getExe' pkgs.hyprland "hyprctl"} output remove tv_out; then
          if ${lib.getExe' pkgs.systemd "systemctl"} --user stop sunshine; then
            ${lib.getExe pkgs.libnotify} -u normal -a "Wireless Display" -i video-display "Wireless TV Display Disabled" "Virtual display removed and Sunshine stopped"
          else
            ${lib.getExe pkgs.libnotify} -u critical -a "Wireless Display" -i video-display "Wireless TV Display Error" "Virtual display removed, but Sunshine could not be stopped"
          fi
        else
          ${lib.getExe pkgs.libnotify} -u critical -a "Wireless Display" -i video-display "Wireless TV Display Error" "Virtual display could not be removed"
        fi
      else
        if ${lib.getExe' pkgs.hyprland "hyprctl"} output create headless tv_out; then
          if ${lib.getExe' pkgs.systemd "systemctl"} --user start sunshine; then
            ${lib.getExe pkgs.libnotify} -u normal -a "Wireless Display" -i video-display "Wireless TV Display Enabled" "Virtual display (1080p@120Hz) created and Sunshine started"
          else
            ${lib.getExe' pkgs.hyprland "hyprctl"} output remove tv_out
            ${lib.getExe pkgs.libnotify} -u critical -a "Wireless Display" -i video-display "Wireless TV Display Error" "Sunshine could not be started"
          fi
        else
          ${lib.getExe pkgs.libnotify} -u critical -a "Wireless Display" -i video-display "Wireless TV Display Error" "Virtual display could not be created"
        fi
      fi
    '';
  in {
    home.packages = [toggleTvDisplay];

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
      package = pkgs.hyprland;
      portalPackage = pkgs.xdg-desktop-portal-hyprland;
      sourceFirst = true;
      xwayland.enable = true;

      systemd = {
        enable = true;
        enableXdgAutostart = true;
        variables = ["--all"];
      };

      # --- Hyprland Settings ---
      settings.config = {
        debug.disable_logs = true;
        ecosystem.no_update_news = true;
        cursor.no_hardware_cursors = true;

        xwayland = {
          force_zero_scaling = true;
          use_nearest_neighbor = true;
        };

        input.kb_options = "ctrl:nocaps";

        general = {
          border_size = 1;
          resize_on_border = true;
          allow_tearing = false;
        };

        animations.enabled = true;

        decoration = {
          rounding = 10;
          rounding_power = 2;
          blur = {
            enabled = true;
            size = 3;
            passes = 1;
            vibrancy = 0.1696;
          };
        };

        misc = {
          force_default_wallpaper = 0;
          disable_hyprland_logo = true;
        };
      };

      # --- Extra Rules & Keybinds ---
      extraConfig = ''
        hl.env("HYPRCURSOR_SIZE", "24")

        -- Headless virtual output for TV wireless display streaming (Sunshine / Moonlight)
        hl.monitor({ output = "tv_out", mode = "1920x1080@120", position = "auto-right", scale = 1 })

        hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

        -- --- Animations ---
        hl.curve("easeOutQuint", { type = "bezier", points = { {0.23, 1}, {0.32, 1} } })
        hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
        hl.curve("linear", { type = "bezier", points = { {0, 0}, {1, 1} } })
        hl.curve("almostLinear", { type = "bezier", points = { {0.5, 0.5}, {0.75, 1.0} } })
        hl.curve("quick", { type = "bezier", points = { {0.15, 0}, {0.1, 1} } })

        hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
        hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
        hl.animation({ leaf = "windows", enabled = true, speed = 4.79, bezier = "easeOutQuint" })
        hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, bezier = "easeOutQuint", style = "popin 87%" })
        hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
        hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
        hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
        hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
        hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
        hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
        hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
        hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
        hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
        hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
        hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
        hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })

        -- --- Window Rules ---
        hl.window_rule({ match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false }, no_focus = true })
        hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })
        hl.window_rule({ match = { class = "^(firefox-nightly)$" }, opacity = "0.95 0.95" })
        hl.window_rule({ match = { class = "^(firefox)$" }, opacity = "0.95 0.95" })
        hl.window_rule({ match = { class = "^(helium)$" }, opacity = "0.95 0.95" })
        hl.window_rule({ match = { class = "^(dev.zed.Zed)$" }, opacity = "0.95 0.95" })
        hl.window_rule({ match = { class = "^(obsidian)$" }, opacity = "0.95 0.95" })
        hl.window_rule({ match = { class = "^(intellij-idea-ultimate-edition)$" }, opacity = "0.95 0.95" })
        hl.window_rule({ match = { class = ".*" }, idle_inhibit = "fullscreen" })

        -- --- Application Variables ---
        local mainMod = "SUPER"
        local brave = "brave"
        local browser = "helium"
        local term = "ghostty"
        local termNew = term .. " -e"
        local code = "code"
        local t3code = "env SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt t3code-desktop"
        local zeditor = "zeditor"
        local fileManager = termNew .. " yazi"
        local fileManager2 = "thunar"

        local function run(keys, cmd)
          hl.bind(keys, hl.dsp.exec_cmd(cmd))
        end

        -- --- Application Keybinds ---
        run(mainMod .. " + F", browser)
        run(mainMod .. " + B", brave)
        run(mainMod .. " + G", browser .. " --new-window https://gemini.google.com/")
        run("SUPER + SHIFT + G", browser .. " --new-window https://chatgpt.com/")
        run("SUPER + SHIFT + C", browser .. " --new-window https://claude.ai/")
        run(mainMod .. " + C", t3code)
        run(mainMod .. " + Z", zeditor)
        run(mainMod .. " + X", code)
        run(mainMod .. " + T", term)
        run("SUPER + SHIFT + T", termNew .. " tmux attach")
        run(mainMod .. " + N", fileManager)
        run("SUPER + SHIFT + N", fileManager2)

        -- --- Window & Session Management ---
        hl.bind(mainMod .. " + W", hl.dsp.window.float({ action = "toggle" }))
        hl.bind("SUPER + SHIFT + Q", hl.dsp.window.close())
        hl.bind("SUPER + SHIFT + M", hl.dsp.exit())
        hl.bind("ALT + Return", hl.dsp.window.fullscreen())

        -- --- VM Passthrough Mode ---
        hl.bind(mainMod .. " + P", hl.dsp.submap("passthru"))
        hl.define_submap("passthru", function()
          hl.bind("SUPER + Escape", hl.dsp.submap("reset"))
        end)

        -- --- Media & Function Keys ---
        run("XF86Display", "${lib.getExe toggleTvDisplay}")
        run("SUPER + SHIFT + V", "${lib.getExe toggleTvDisplay}")
        run("XF86MonBrightnessUp", "brightnessctl -q s +10%")
        run("XF86MonBrightnessDown", "brightnessctl -q s 10%-")
        run("XF86AudioRaiseVolume", "wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+")
        run("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
        run("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
        run("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
        run("XF86AudioPlay", "playerctl play-pause")
        run("XF86AudioPause", "playerctl pause")
        run("XF86AudioNext", "playerctl next")
        run("XF86AudioPrev", "playerctl previous")

        -- --- Navigation & Focus (Vim keys) ---
        for key, direction in pairs({ h = "l", l = "r", j = "d", k = "u" }) do
          hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = direction }))
        end

        -- --- Workspaces ---
        for i = 1, 10 do
          local key = i % 10
          hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
          hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
        end

        -- --- Special Workspace & Mouse Bindings ---
        hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
        hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
        hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
        hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
        hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
        hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
        hl.bind(mainMod .. " + ALT + mouse:272", hl.dsp.window.resize(), { mouse = true })

        -- --- Autostart Daemons ---
        hl.on("hyprland.start", function()
          hl.exec_cmd("nm-applet")
          hl.exec_cmd("blueman-applet")
          hl.exec_cmd("localsend_app --hidden")
        end)
      '';
    };
  };

  profiles.desktop.nixos = {pkgs, ...}: {
    # --- Wayland Session Environment ---
    environment.sessionVariables = {
      XDG_SESSION_TYPE = "wayland";
      XDG_CURRENT_DESKTOP = "Hyprland";
      XDG_SESSION_DESKTOP = "Hyprland";

      NIXOS_OZONE_WL = "1";
      GDK_BACKEND = "wayland,x11";
      QT_QPA_PLATFORM = "wayland;xcb";
      JAVA_AWT_WM_NONREPARENTING = "1";
      WLR_NO_HARDWARE_CURSORS = "1";
      MOZ_ENABLE_WAYLAND = "1";
      ELECTRON_OZONE_PLATFORM_HINT = "wayland";
    };

    # --- Portals ---
    xdg.portal = {
      enable = true;
      wlr.enable = false;
      xdgOpenUsePortal = true;
      extraPortals = [
        pkgs.xdg-desktop-portal-hyprland
        pkgs.xdg-desktop-portal-gtk
      ];
      config.common.default = ["hyprland"];
    };
  };
}
