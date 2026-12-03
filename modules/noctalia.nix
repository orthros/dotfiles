{
  config,
  lib,
  pkgs,
  ...
}:

let
  theme = config.dotfiles.theme;
  cfg = config.dotfiles.desktop;
  stripHash = c: lib.removePrefix "#" c;
  wallpaperPath = "${config.xdg.configHome}/wallpapers/cherry_blossoms.jpg";

  swayOutputScaleConfig = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (name: scale: "output ${name} scale ${toString scale}") cfg.outputScale
  );

  hyprlandOutputScaleConfig = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      name: scale: "monitor = ${name}, preferred, auto, ${toString scale}"
    ) cfg.outputScale
  );

  umbrielOutputScaleConfig = lib.concatStringsSep "\n\n" (
    lib.mapAttrsToList (name: scale: ''
      [output."${name}"]
      scale = ${toString scale}
    '') cfg.outputScale
  );

  formatTomlValue =
    v:
    if builtins.isBool v then
      (if v then "true" else "false")
    else if builtins.isInt v || builtins.isFloat v then
      toString v
    else if builtins.isString v then
      builtins.toJSON v
    else if builtins.isList v then
      "[${lib.concatStringsSep ", " (map formatTomlValue v)}]"
    else if builtins.isAttrs v then
      "{ ${lib.concatStringsSep ", " (lib.mapAttrsToList (k: val: "${k} = ${formatTomlValue val}") v)} }"
    else
      throw "Unsupported TOML value type in dotfiles.desktop.umbriel.extraKeybinds";

  defaultUmbrielKeybinds = {
    # Application & session bindings
    "Mod+Return" = {
      action = "spawn alacritty";
      repeat = false;
    };
    "Mod+D" = {
      action = "spawn rofi -show run -theme oneorthros.rasi";
      repeat = false;
    };
    "Mod+Shift+Q" = {
      action = "window-close";
      repeat = false;
    };
    "Mod+Q" = {
      action = "window-close";
      repeat = false;
    };
    "Mod+L" = {
      action = "spawn noctalia msg session lock";
      repeat = false;
    };
    "Mod+I" = {
      action = "spawn google-chrome-stable --incognito";
      repeat = false;
    };
    "Mod+G" = {
      action = "spawn google-chrome-stable";
      repeat = false;
    };
    "Mod+P" = {
      action = "spawn noctalia msg panel-toggle clipboard";
      repeat = false;
    };
    "Mod+C" = {
      action = "spawn noctalia msg panel-toggle control-center";
      repeat = false;
    };

    # Reload / exit / shortcuts inhibit
    "Mod+Shift+C" = {
      action = "config-reload";
      repeat = false;
    };
    "Mod+Shift+R" = {
      action = "config-reload";
      repeat = false;
    };
    "Mod+Shift+E" = {
      action = "session-quit";
      repeat = false;
    };
    "Mod+Escape" = {
      action = "session-quit";
      repeat = false;
    };
    "Mod+Shift+Escape" = {
      action = "shortcuts-inhibit-toggle";
      allow_when_inhibited = true;
      repeat = false;
    };

    # Focus navigation (matching Sway j/k/semicolon and arrow keys)
    "Mod+J" = "window-focus-left";
    "Mod+K" = "window-focus-down";
    "Mod+semicolon" = "window-focus-right";
    "Mod+Left" = "window-focus-left";
    "Mod+Down" = "window-focus-down";
    "Mod+Up" = "window-focus-up";
    "Mod+Right" = "window-focus-right";

    # Move workspace to monitor
    "Mod+Shift+Left" = "workspace-move-to-output-left";
    "Mod+Shift+Right" = "workspace-move-to-output-right";

    # Move focused window (matching Sway Shift+j/k/l/semicolon and Shift+Down/Up)
    "Mod+Shift+J" = "window-move-left";
    "Mod+Shift+K" = "window-move-down";
    "Mod+Shift+L" = "window-move-up";
    "Mod+Shift+semicolon" = "window-move-right";
    "Mod+Shift+Down" = "window-move-down";
    "Mod+Shift+Up" = "window-move-up";

    # Layout, split, and container bindings
    "Mod+F" = {
      action = "window-toggle-fullscreen";
      repeat = false;
    };
    "Mod+M" = {
      action = "window-toggle-maximize";
      repeat = false;
    };
    "Mod+S" = {
      action = "workspace-set-layout toggle dwindle scrolling master stacking";
      repeat = false;
    };
    "Mod+W" = {
      action = "column-toggle-tabbed";
      repeat = false;
    };
    "Mod+E" = "layout-toggle-split";
    "Mod+A" = "column-focus-tab-next";
    "Mod+Comma" = "window-consume-left";
    "Mod+Period" = "window-consume-right";
    "Mod+O" = {
      action = "overview-toggle";
      repeat = false;
    };

    # Floating & focus mode toggle
    "Mod+Shift+Space" = {
      action = "window-toggle-floating";
      repeat = false;
    };
    "Mod+Space" = {
      action = "window-focus-switch-floating";
      repeat = false;
    };

    # Switch to workspace 1-10
    "Mod+1" = "workspace-switch 1";
    "Mod+2" = "workspace-switch 2";
    "Mod+3" = "workspace-switch 3";
    "Mod+4" = "workspace-switch 4";
    "Mod+5" = "workspace-switch 5";
    "Mod+6" = "workspace-switch 6";
    "Mod+7" = "workspace-switch 7";
    "Mod+8" = "workspace-switch 8";
    "Mod+9" = "workspace-switch 9";
    "Mod+0" = "workspace-switch 10";

    # Move focused container to workspace 1-10 (silently, matching Sway)
    "Mod+Shift+1" = "window-move-to-workspace-silent 1";
    "Mod+Shift+2" = "window-move-to-workspace-silent 2";
    "Mod+Shift+3" = "window-move-to-workspace-silent 3";
    "Mod+Shift+4" = "window-move-to-workspace-silent 4";
    "Mod+Shift+5" = "window-move-to-workspace-silent 5";
    "Mod+Shift+6" = "window-move-to-workspace-silent 6";
    "Mod+Shift+7" = "window-move-to-workspace-silent 7";
    "Mod+Shift+8" = "window-move-to-workspace-silent 8";
    "Mod+Shift+9" = "window-move-to-workspace-silent 9";
    "Mod+Shift+0" = "window-move-to-workspace-silent 10";

    # Scratchpad (matching Sway Shift+minus and Shift+equal)
    "Mod+Shift+minus" = {
      action = "window-move-to-scratchpad";
      repeat = false;
    };
    "Mod+Shift+equal" = {
      action = "scratchpad-toggle";
      repeat = false;
    };

    # Resize submap (matching Sway mode "resize")
    "Mod+R" = {
      action = "submap resize";
      repeat = false;
    };
    "submap[resize],J" = "window-modify-primary-extent -0.05";
    "submap[resize],K" = "window-modify-secondary-extent 0.05";
    "submap[resize],L" = "window-modify-secondary-extent -0.05";
    "submap[resize],semicolon" = "window-modify-primary-extent 0.05";
    "submap[resize],Left" = "window-modify-primary-extent -0.05";
    "submap[resize],Down" = "window-modify-secondary-extent 0.05";
    "submap[resize],Up" = "window-modify-secondary-extent -0.05";
    "submap[resize],Right" = "window-modify-primary-extent 0.05";
    "submap[resize],Return" = "submap reset";
    "submap[resize],Escape" = "submap reset";

    # Audio, media, and brightness controls via Noctalia OSD
    "XF86AudioRaiseVolume" = {
      action = "spawn noctalia msg volume-up";
      allow_when_locked = true;
    };
    "XF86AudioLowerVolume" = {
      action = "spawn noctalia msg volume-down";
      allow_when_locked = true;
    };
    "XF86AudioMute" = {
      action = "spawn noctalia msg volume-mute";
      allow_when_locked = true;
      repeat = false;
    };
    "XF86AudioMicMute" = {
      action = "spawn noctalia msg mic-mute";
      allow_when_locked = true;
      repeat = false;
    };
    "XF86AudioPlay" = {
      action = "spawn noctalia msg media toggle";
      allow_when_locked = true;
      repeat = false;
    };
    "XF86AudioNext" = {
      action = "spawn noctalia msg media next";
      allow_when_locked = true;
    };
    "XF86AudioPrev" = {
      action = "spawn noctalia msg media previous";
      allow_when_locked = true;
    };
    "XF86MonBrightnessUp" = {
      action = "spawn noctalia msg brightness-up";
      allow_when_locked = true;
    };
    "XF86MonBrightnessDown" = {
      action = "spawn noctalia msg brightness-down";
      allow_when_locked = true;
    };

    # Screenshots via Noctalia
    "Print" = {
      action = "spawn noctalia msg screenshot-fullscreen";
      repeat = false;
    };
    "Mod+Print" = {
      action = "spawn noctalia msg screenshot-region";
      repeat = false;
    };
    "Shift+Print" = {
      action = "spawn noctalia msg screenshot-region";
      repeat = false;
    };

    # Notification dismissal via Noctalia
    "Ctrl+Space" = {
      action = "spawn noctalia msg notification-clear-active";
      repeat = false;
    };
    "Ctrl+Shift+Space" = {
      action = "spawn noctalia msg notification-clear-history";
      repeat = false;
    };

    # Mouse wheel workspace navigation
    "Mod+WheelDown" = {
      action = "workspace-next";
      cooldown_ms = 150;
    };
    "Mod+WheelUp" = {
      action = "workspace-previous";
      cooldown_ms = 150;
    };
  };

  mergedUmbrielKeybinds = lib.filterAttrs (_: v: v != null) (
    defaultUmbrielKeybinds // cfg.umbriel.extraKeybinds
  );

  umbrielKeybindsToml = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (k: v: "${builtins.toJSON k} = ${formatTomlValue v}") mergedUmbrielKeybinds
  );

  paletteColors = {
    mError = theme.error;
    mHover = theme.surfaceHover;
    mOnError = theme.bg;
    mOnHover = theme.fg;
    mOnPrimary = theme.bg;
    mOnSecondary = theme.bg;
    mOnSurface = theme.fg;
    mOnSurfaceVariant = theme.fgMuted;
    mOnTertiary = theme.bg;
    mOutline = theme.slate;
    mPrimary = theme.accent;
    mSecondary = theme.teal;
    mShadow = theme.bg;
    mSurface = theme.bg;
    mSurfaceVariant = theme.surface;
    mTertiary = theme.lavender;
    terminal = {
      background = theme.bg;
      foreground = theme.fg;
      cursor = theme.fg;
      cursorText = theme.bg;
      selectionBg = theme.surfaceHover;
      selectionFg = theme.fg;
      normal = {
        inherit (theme) green cyan;
        black = theme.bg;
        red = theme.error;
        yellow = theme.amber;
        blue = theme.accent;
        magenta = theme.lavender;
        white = theme.fgMuted;
      };
      bright = {
        black = theme.slate;
        red = theme.urgent;
        green = theme.aqua;
        yellow = theme.orange;
        blue = theme.accent;
        magenta = theme.purple;
        cyan = theme.teal;
        white = theme.fg;
      };
    };
  };

  baseSwayConfig = builtins.readFile ../config/sway/config;

  swayConfigForNoctalia =
    builtins.replaceStrings
      [
        "set $locker sh -c 'if command -v sway-lock-session >/dev/null 2>&1; then exec sway-lock-session; else exec swaylock; fi'"
        "bindsym XF86AudioRaiseVolume exec wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+ #increase sound volume"
        "bindsym XF86AudioLowerVolume exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- #decrease sound volume"
        "bindsym XF86AudioMute exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle # mute sound"
        "bindsym XF86AudioMicMute exec wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle # mute mic"
        "bindsym XF86MonBrightnessUp exec brightnessctl set +5% # increase screen brightness"
        "bindsym XF86MonBrightnessDown exec brightnessctl set 5%- # decrease screen brightness"
        "bindsym Print exec \"grimshot copy output\""
        "bindsym $mod+Print exec \"grimshot copy area\""
        "bindsym Shift+Print exec \"grimshot copy area\""
        "bar swaybar_command waybar"
        "bindsym Ctrl+Space exec makoctl dismiss"
        "bindsym Ctrl+Shift+Space exec makoctl dismiss --all"
        "output \"*\" background \${HOME}/.config/wallpapers/cherry_blossoms.jpg fill"
        "exec wl-paste --type text --watch cliphist store"
        "exec wl-paste --type image --watch cliphist store"
        "bindsym $mod+p exec cliphist list | rofi -dmenu -theme oneorthros.rasi | cliphist decode | wl-copy"
        "exec sh -c 'if ! systemctl --user cat sway-session.target >/dev/null 2>&1; then mako & swayidle -w timeout 300 \"swaylock\" timeout 600 \"swaymsg \\\"output * power off\\\"\" resume \"swaymsg \\\"output * power on\\\"\" before-sleep \"swaylock\" lock \"swaylock\" & fi'"
      ]
      [
        "set $locker noctalia msg session lock"
        "bindsym XF86AudioRaiseVolume exec noctalia msg volume-up"
        "bindsym XF86AudioLowerVolume exec noctalia msg volume-down"
        "bindsym XF86AudioMute exec noctalia msg volume-mute"
        "bindsym XF86AudioMicMute exec noctalia msg mic-mute"
        "bindsym XF86MonBrightnessUp exec noctalia msg brightness-up"
        "bindsym XF86MonBrightnessDown exec noctalia msg brightness-down"
        "bindsym Print exec noctalia msg screenshot-fullscreen"
        "bindsym $mod+Print exec noctalia msg screenshot-region"
        "bindsym Shift+Print exec noctalia msg screenshot-region"
        "# Bar provided by Noctalia shell service"
        "bindsym Ctrl+Space exec noctalia msg notification-clear-active"
        "bindsym Ctrl+Shift+Space exec noctalia msg notification-clear-history"
        "# Wallpaper managed by Noctalia shell service"
        "# Clipboard history managed by Noctalia shell service"
        ""
        "bindsym $mod+p exec noctalia msg panel-toggle clipboard\nbindsym $mod+c exec noctalia msg panel-toggle control-center"
        "# Notifications, idle, and lockscreen managed by Noctalia shell service"
      ]
      baseSwayConfig
    + lib.optionalString (cfg.outputScale != { }) "\n${swayOutputScaleConfig}\n"
    + lib.optionalString (cfg.sway.extraConfig != "") "\n${cfg.sway.extraConfig}\n";

  hyprlandConfigForNoctalia = ''
    # Hyprland configuration matching Sway keybindings & Noctalia Shell integration
    ${hyprlandOutputScaleConfig}
    monitor = , preferred, auto, auto

    $mod = SUPER
    $term = alacritty
    $menu = rofi -show run -theme oneorthros.rasi
    $locker = noctalia msg session lock

    # Synchronize Wayland session environment (systemd + D-Bus) and start noctalia
    exec-once = sh -c 'systemctl --user import-environment DISPLAY WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP; dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP 2>/dev/null || true; busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus ReloadConfig >/dev/null 2>&1 || true; systemctl --user start sway-session.target 2>/dev/null || true'

    env = XCURSOR_SIZE,24
    env = QT_QPA_PLATFORM,wayland
    env = QT_WAYLAND_DISABLE_WINDOWDECORATION,1
    env = SDL_VIDEODRIVER,wayland
    env = _JAVA_AWT_WM_NONREPARENTING,1
    env = MOZ_ENABLE_WAYLAND,1

    input {
        kb_layout = us
        follow_mouse = 1
        touchpad {
            natural_scroll = false
        }
        sensitivity = 0
    }

    cursor {
        hide_on_key_press = true
    }

    general {
        gaps_in = 5
        gaps_out = 10
        border_size = 2
        col.active_border = rgb(${stripHash theme.accent})
        col.inactive_border = rgb(${stripHash theme.surfaceHover})
        layout = dwindle
        allow_tearing = false
    }

    group {
        col.border_active = rgb(${stripHash theme.teal})
        col.border_inactive = rgb(${stripHash theme.slate})
        col.border_locked_active = rgb(${stripHash theme.urgent})
        col.border_locked_inactive = rgb(${stripHash theme.slate})

        groupbar {
            font_family = ${theme.fontFamily}
            font_size = 10
            text_color = rgb(${stripHash theme.fg})
            col.active = rgb(${stripHash theme.accent})
            col.inactive = rgb(${stripHash theme.surface})
            col.locked_active = rgb(${stripHash theme.urgent})
            col.locked_inactive = rgb(${stripHash theme.surface})
        }
    }

    decoration {
        rounding = 0
        active_opacity = 0.9
        inactive_opacity = 0.9
        fullscreen_opacity = 1.0

        blur {
            enabled = true
            size = 3
            passes = 1
        }

        shadow {
            enabled = true
            range = 4
            render_power = 3
            color = rgba(${stripHash theme.bg}ee)
        }
    }

    animations {
        enabled = true
        bezier = myBezier, 0.05, 0.9, 0.1, 1.05
        animation = windows, 1, 7, myBezier
        animation = windowsOut, 1, 7, default, popin 80%
        animation = border, 1, 10, default
        animation = borderangle, 1, 8, default
        animation = fade, 1, 7, default
        animation = workspaces, 1, 6, default
    }

    dwindle {
        pseudotile = true
        preserve_split = true
        force_split = 2
    }

    master {
        new_status = master
    }

    misc {
        force_default_wallpaper = 0
        disable_hyprland_logo = true
    }

    # Window rules matching Sway configuration
    windowrulev2 = suppressevent maximize, class:.*
    windowrulev2 = noborder, class:^(Spotify|Spotify Premium|spotify)$
    windowrulev2 = float, class:^(Gimp|gimp)$
    windowrulev2 = float, class:(?i).*pavucontrol.*
    windowrulev2 = opacity 1.0 override 1.0 override, class:^(google-chrome|Google-chrome)$

    # Application & session bindings
    bind = $mod, Return, exec, $term
    bind = $mod, D, exec, $menu
    bind = $mod SHIFT, Q, killactive,
    bind = $mod, L, exec, $locker
    bind = $mod, I, exec, google-chrome-stable --incognito
    bind = $mod, G, exec, google-chrome-stable
    bind = $mod, P, exec, noctalia msg panel-toggle clipboard
    bind = $mod, C, exec, noctalia msg panel-toggle control-center

    # Reload / restart / exit
    bind = $mod SHIFT, C, exec, hyprctl reload
    bind = $mod SHIFT, R, exec, hyprctl reload
    bind = $mod SHIFT, E, exit,

    # Focus navigation (matching Sway j/k/semicolon and arrow keys)
    bind = $mod, J, movefocus, l
    bind = $mod, K, movefocus, d
    bind = $mod, semicolon, movefocus, r
    bind = $mod, left, movefocus, l
    bind = $mod, down, movefocus, d
    bind = $mod, up, movefocus, u
    bind = $mod, right, movefocus, r

    # Move workspace to monitor
    bind = $mod SHIFT, left, movecurrentworkspacetomonitor, l
    bind = $mod SHIFT, right, movecurrentworkspacetomonitor, r

    # Move focused window (matching Sway Shift+j/k/l/semicolon and Shift+Down/Up)
    bind = $mod SHIFT, J, movewindow, l
    bind = $mod SHIFT, K, movewindow, d
    bind = $mod SHIFT, L, movewindow, u
    bind = $mod SHIFT, semicolon, movewindow, r
    bind = $mod SHIFT, down, movewindow, d
    bind = $mod SHIFT, up, movewindow, u

    # Split orientation & container layouts
    bind = $mod, backslash, layoutmsg, preselect r
    bind = $mod, minus, layoutmsg, preselect d
    bind = $mod, F, fullscreen, 0
    bind = $mod, S, togglegroup,
    bind = $mod, W, togglegroup,
    bind = $mod, E, togglesplit,
    bind = $mod, A, changegroupactive, b

    # Floating & focus mode toggle
    bind = $mod SHIFT, space, togglefloating,
    bind = $mod, space, cyclenext,

    # Switch to workspace 1-10
    bind = $mod, 1, workspace, 1
    bind = $mod, 2, workspace, 2
    bind = $mod, 3, workspace, 3
    bind = $mod, 4, workspace, 4
    bind = $mod, 5, workspace, 5
    bind = $mod, 6, workspace, 6
    bind = $mod, 7, workspace, 7
    bind = $mod, 8, workspace, 8
    bind = $mod, 9, workspace, 9
    bind = $mod, 0, workspace, 10

    # Move focused container to workspace 1-10 (silently, matching Sway)
    bind = $mod SHIFT, 1, movetoworkspacesilent, 1
    bind = $mod SHIFT, 2, movetoworkspacesilent, 2
    bind = $mod SHIFT, 3, movetoworkspacesilent, 3
    bind = $mod SHIFT, 4, movetoworkspacesilent, 4
    bind = $mod SHIFT, 5, movetoworkspacesilent, 5
    bind = $mod SHIFT, 6, movetoworkspacesilent, 6
    bind = $mod SHIFT, 7, movetoworkspacesilent, 7
    bind = $mod SHIFT, 8, movetoworkspacesilent, 8
    bind = $mod SHIFT, 9, movetoworkspacesilent, 9
    bind = $mod SHIFT, 0, movetoworkspacesilent, 10

    # Scratchpad (special workspace)
    bind = $mod SHIFT, minus, movetoworkspacesilent, special:scratchpad
    bind = $mod SHIFT, equal, togglespecialworkspace, scratchpad

    # Resize submap (matching Sway mode "resize")
    bind = $mod, R, submap, resize
    submap = resize
    binde = , J, resizeactive, -10 0
    binde = , K, resizeactive, 0 10
    binde = , L, resizeactive, 0 -10
    binde = , semicolon, resizeactive, 10 0
    binde = , left, resizeactive, -10 0
    binde = , down, resizeactive, 0 10
    binde = , up, resizeactive, 0 -10
    binde = , right, resizeactive, 10 0
    bind = , Return, submap, reset
    bind = , escape, submap, reset
    submap = reset

    # Audio & brightness controls via Noctalia OSD
    bindel = , XF86AudioRaiseVolume, exec, noctalia msg volume-up
    bindel = , XF86AudioLowerVolume, exec, noctalia msg volume-down
    bindl = , XF86AudioMute, exec, noctalia msg volume-mute
    bindl = , XF86AudioMicMute, exec, noctalia msg mic-mute
    bindel = , XF86MonBrightnessUp, exec, noctalia msg brightness-up
    bindel = , XF86MonBrightnessDown, exec, noctalia msg brightness-down

    # Screenshots via Noctalia
    bind = , Print, exec, noctalia msg screenshot-fullscreen
    bind = $mod, Print, exec, noctalia msg screenshot-region
    bind = SHIFT, Print, exec, noctalia msg screenshot-region

    # Notification dismissal via Noctalia
    bind = CTRL, space, exec, noctalia msg notification-clear-active
    bind = CTRL SHIFT, space, exec, noctalia msg notification-clear-history

    # Clamshell mode
    bindl = , switch:on:Lid Switch, exec, hyprctl keyword monitor "eDP-1, disable"
    bindl = , switch:off:Lid Switch, exec, hyprctl keyword monitor "eDP-1, preferred, auto, auto"

    # Mouse bindings (floating_modifier $mod)
    bindm = $mod, mouse:272, movewindow
    bindm = $mod, mouse:273, resizewindow
    bind = $mod, mouse_down, workspace, e+1
    bind = $mod, mouse_up, workspace, e-1
    ${lib.optionalString (cfg.hyprland.extraConfig != "") "\n${cfg.hyprland.extraConfig}\n"}
  '';

  rawUmbrielConfig = pkgs.writeText "umbriel-config.toml" ''
    # Umbriel configuration matching Sway/Hyprland keybindings & Noctalia Shell integration

    [general]
    autostart = ["noctalia"]
    mod_key = "Super"
    xwayland = true
    show_cheatsheet = false

    [environment]
    QT_QPA_PLATFORM = "wayland"
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1"
    SDL_VIDEODRIVER = "wayland"
    _JAVA_AWT_WM_NONREPARENTING = "1"
    MOZ_ENABLE_WAYLAND = "1"

    [events]
    lid_close = "umbriel msg output-disable eDP-1"
    lid_open = "umbriel msg output-enable eDP-1"

    ${umbrielOutputScaleConfig}

    [input.keyboard]
    layout = "us"
    numlock_toggle = true

    [input.focus]
    follows_mouse = true

    [input.cursor]
    size = 24
    hide_when_typing = true

    [input.touchpad]
    tap = true
    natural_scroll = false

    [colors]
    background = "${theme.bg}FF"
    text_primary = "${theme.fg}FF"
    text_muted = "${theme.fgMuted}FF"
    accent_primary = "${theme.accent}FF"
    accent_secondary = "${theme.teal}FF"
    warning = "${theme.amber}FF"
    error = "${theme.error}FF"
    insert_hint = "${theme.accent}80"
    backdrop = "${theme.bg}FF"
    shadow = "${theme.bg}EE"

    [colors.border]
    focused = "${theme.accent}FF"
    unfocused = "${theme.surfaceHover}FF"
    outer = "${theme.surface}FF"

    [colors.overview]
    background_tint = "${theme.bg}30"
    workspace_background = "${theme.surface}44"
    badge = "${theme.accent}FF"

    [colors.tab_bar]
    background = "${theme.surface}FF"
    text = "${theme.fgMuted}FF"
    active = "${theme.accent}FF"
    active_text = "${theme.bg}FF"
    active_unfocused = "${theme.surfaceHover}FF"
    active_unfocused_text = "${theme.fg}FF"
    urgent = "${theme.urgent}FF"
    urgent_text = "${theme.bg}FF"

    [appearance]
    prefer_no_csd = true
    border_width = 2
    outer_border_width = 0
    corner_radius = 0

    [appearance.blur]
    enabled = true
    radius = 3
    passes = 1

    [appearance.shadow]
    enabled = true
    softness = 4
    offset_x = 0
    offset_y = 0

    [appearance.tab_bar]
    font = "${theme.fontFamily} 10"

    [effects.preset.audio]
    kind = "border"
    shader = "effects/border/audio/shader.glsl"
    animated = false

    [effects]
    border = "audio"

    [layout]
    mode = "dwindle"
    gap = 10
    extent_presets = [0.333, 0.5, 0.667]

    [layout.dwindle]
    preserve_split = true

    [layout.scrolling]
    default_extent_fraction = 0.5

    [keybinds]
    ${umbrielKeybindsToml}

    # Window rules matching Sway/Hyprland configuration
    [[window_rule]]
    opacity = 0.9
    blur = true

    [[window_rule]]
    match.app_id = "^dev\\.noctalia\\.Noctalia$"
    default_floating = true
    default_floating_size_px = { width = 1020, height = 900 }

    [[window_rule]]
    match.app_id = "^dev\\.noctalia\\.UmbrielSharePicker$"
    default_floating = true
    default_floating_size_px = { width = 800, height = 600 }

    [[window_rule]]
    match.title = "^(Picture-in-Picture|Picture in picture)$"
    default_floating = true
    default_maximize = false
    default_position = { x = 20, y = 20, anchor = "bottom_right" }

    [[window_rule]]
    match.title = "^notificationtoasts_.+_desktop"
    default_position = { x = 0, y = 0, anchor = "bottom_right" }
    default_focused = false
    default_pinned = true

    [[window_rule]]
    match.app_id = "^(Spotify|Spotify Premium|spotify)$"
    border_width = 0

    [[window_rule]]
    match.app_id = "^(Gimp|gimp)"
    default_floating = true

    [[window_rule]]
    match.app_id = "(pavucontrol|Pavucontrol)"
    default_floating = true

    [[window_rule]]
    match.app_id = "^(google-chrome|Google-chrome)$"
    opacity = 1.0

    # Layer rules for Noctalia shell surfaces
    [[layer_rule]]
    match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$"
    blur = true
    blur_ignore_alpha = 0.5
    blur_popups = true

    [[layer_rule]]
    match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$"
    blur_optimized = false

    # Persistent workspaces 1-10 across all dynamic outputs so Mod+1..0 can jump directly
    [[workspace]]
    name = "1"

    [[workspace]]
    name = "2"

    [[workspace]]
    name = "3"

    [[workspace]]
    name = "4"

    [[workspace]]
    name = "5"

    [[workspace]]
    name = "6"

    [[workspace]]
    name = "7"

    [[workspace]]
    name = "8"

    [[workspace]]
    name = "9"

    [[workspace]]
    name = "10"

    [hot_corners.top_left]
    enabled = true
    delay_ms = 500
    action = "overview-open"
    ${lib.optionalString (cfg.umbriel.extraConfig != "") "\n${cfg.umbriel.extraConfig}\n"}
  '';

  umbrielConfigForNoctalia = pkgs.runCommand "umbriel-config.toml" { } ''
    tmpdir="$(mktemp -d)"
    cp ${rawUmbrielConfig} "$tmpdir/config.toml"
    ln -s ${pkgs.umbriel}/share/umbriel/effects "$tmpdir/effects"
    ${lib.getExe pkgs.umbriel} config validate -c "$tmpdir/config.toml"
    cp "$tmpdir/config.toml" $out
  '';
in
{
  options.dotfiles.desktop = {
    noctalia.enable = lib.mkOption {
      type = lib.types.bool;
      default = pkgs.stdenv.hostPlatform.isLinux;
      description = "Whether to enable the Noctalia Wayland desktop shell and synchronized Sway/Hyprland/Umbriel configurations.";
    };

    outputScale = lib.mkOption {
      type = lib.types.attrsOf lib.types.number;
      default = { };
      example = {
        eDP-1 = 2.0;
      };
      description = "Per-output scale factor overrides applied across Umbriel, Sway, and Hyprland.";
    };

    umbriel = {
      extraKeybinds = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.nullOr (lib.types.either lib.types.str (lib.types.attrsOf lib.types.anything))
        );
        default = { };
        example = {
          "Mod+D" = {
            action = "spawn noctalia msg panel-toggle launcher";
            repeat = false;
          };
          "Mod+Escape" = null;
        };
        description = "Per-keybind overrides merged into Umbriel's `[keybinds]` table. Set a key to `null` to unbind a default binding.";
      };

      extraConfig = lib.mkOption {
        type = lib.types.lines;
        default = "";
        description = "Extra raw TOML configuration appended to `umbriel/config.toml` (validated at build time by `umbriel config validate`).";
      };
    };

    hyprland.extraConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Extra configuration lines appended to `hypr/hyprland.conf`.";
    };

    sway.extraConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Extra configuration lines appended to `sway/config`.";
    };
  };

  config = lib.mkIf cfg.noctalia.enable {
    # Bind Wayland systemd user services (including noctalia.service) to
    # graphical-session.target, which is activated by umbriel.service as well as
    # sway-session.target (started by Sway and Hyprland).
    wayland.systemd.target = "graphical-session.target";

    systemd.user.targets.sway-session = {
      Unit = {
        Description = "Sway compositor session";
        Documentation = [ "man:systemd.special(7)" ];
        BindsTo = [ "graphical-session.target" ];
        Wants = [ "graphical-session-pre.target" ];
        After = [ "graphical-session-pre.target" ];
      };
    };

    # Skip starting noctalia.service if the compositor's native autostart
    # (e.g. Umbriel) has already acquired the Wayland display instance lock,
    # avoiding a 5x restart loop into start-limit-hit.
    systemd.user.services.noctalia.Service.ExecCondition =
      let
        checkNoctaliaLock = pkgs.writeShellScript "noctalia-check-lock" ''
          lockfile="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/noctalia-''${WAYLAND_DISPLAY:-wayland-0}.lock"
          exec ${pkgs.util-linux}/bin/flock -n "$lockfile" true
        '';
      in
      lib.mkDefault "${checkNoctaliaLock}";

    programs.luciole.enable = lib.mkDefault true;

    xdg = {
      userDirs = {
        enable = lib.mkDefault true;
        setSessionVariables = lib.mkDefault true;
      };

      mimeApps = {
        enable = lib.mkDefault true;
        defaultApplications = {
          "inode/directory" = lib.mkDefault [ "dev.noctalia.luciole.desktop" ];
        };
      };
    };

    dconf = {
      enable = lib.mkDefault true;
      settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = lib.mkDefault "prefer-dark";
        };
      };
    };

    programs.noctalia = {
      enable = true;
      package = lib.mkDefault pkgs.noctalia;
      systemd.enable = lib.mkDefault true;

      customPalettes.dotfiles = {
        dark = paletteColors;
        light = paletteColors;
      };

      settings = lib.mapAttrsRecursive (_: lib.mkDefault) {
        shell = {
          font_family = theme.fontFamily;
          clipboard_enabled = true;
          setup_wizard_enabled = false;
          umbriel_audio_provider_enabled = true;
          greeter_sync = {
            auto_sync = true;
          };
        };

        theme = {
          mode = "dark";
          source = "custom";
          custom_palette = "dotfiles";
        };

        bar.default = {
          position = "bottom";
          enabled = true;
          thickness = 30;
          background_opacity = 0.0;
          compositor_blur = false;
          shadow = false;
          border_width = 0.0;
          radius = 0;
          concave_edge_corners = false;
          margin_ends = 0;
          margin_edge = 4;
          padding = 10;
          widget_spacing = 8;

          # Individual rounded bubble capsules per module matching Waybar style.scss
          capsule = true;
          capsule_fill = "surface_container";
          capsule_foreground = "on_surface";
          capsule_radius = 10.0;
          capsule_padding = 12.0;
          capsule_thickness = 0.88;
          capsule_opacity = 1.0;

          start = [ "workspaces" ];
          center = [ "media" ];
          end = [
            "lock_keys"
            "caffeine"
            "volume"
            "network"
            "disk"
            "cpu"
            "memory"
            "battery"
            "clock"
            "tray"
          ];
        };

        widget = {
          workspaces = {
            style = "minimal";
            show_labels = true;
            label_source = "id";
            hide_when_empty = true;
            focused_color = "primary";
            occupied_color = "on_surface_variant";
            empty_color = "outline_variant";
            urgent_color = theme.urgent;
            scroll_repeat = "steps";
          };

          media = {
            artist_first = true;
            max_length = 220;
            hide_when_no_media = true;
          };

          lock_keys = {
            display = "short";
            show_caps_lock = true;
            show_num_lock = false;
            show_scroll_lock = false;
            hide_when_off = true;
          };

          volume = {
            device = "output";
            show_glyph = true;
            show_label = true;
            mute_color = "outline_variant";
          };

          network = {
            show_label = true;
          };

          disk = {
            type = "sysmon";
            stat = "disk_free";
            path = "/";
            visualization = "none";
            show_glyph = true;
            show_value = true;
            glyph_position = "before";
          };

          cpu = {
            type = "sysmon";
            stat = "cpu_usage";
            visualization = "none";
            show_glyph = true;
            show_value = true;
            glyph_position = "after";
          };

          memory = {
            type = "sysmon";
            stat = "ram_pct";
            visualization = "none";
            show_glyph = true;
            show_value = true;
            glyph_position = "after";
          };

          battery = {
            display_mode = "glyph";
            show_label = true;
            label_content = "percent";
            device = "auto";
          };

          clock = {
            format = "{:%Y-%m-%d %H:%M}";
            tooltip_format = "{:%A, %B %d, %Y}";
          };

          tray = {
            drawer = false;
            hide_passive = true;
            capsule_fill = theme.surfaceAlt;
          };
        };

        notification = {
          enable_daemon = true;
        };

        osd = {
          enabled = true;
        };

        lockscreen = {
          enabled = true;
          lock_before_suspend = true;
          wallpaper = wallpaperPath;
        };

        idle = {
          behavior = {
            lock = {
              action = "lock";
              enabled = true;
              timeout = 300.0;
            };
            screen-off = {
              action = "screen_off";
              enabled = true;
              timeout = 600.0;
            };
          };
        };

        wallpaper = {
          enabled = true;
          directory = "${config.xdg.configHome}/wallpapers";
          default.path = wallpaperPath;
          last.path = wallpaperPath;
        };
      };
    };

    xdg.configFile = {
      "sway/config".text = lib.mkForce swayConfigForNoctalia;
      "hypr/hyprland.conf".text = lib.mkDefault hyprlandConfigForNoctalia;
      "umbriel/config.toml".source = lib.mkDefault umbrielConfigForNoctalia;
      "umbriel/effects/border/audio/shader.glsl".source =
        lib.mkDefault "${pkgs.umbriel}/share/umbriel/effects/border/audio/shader.glsl";
    };
  };
}
