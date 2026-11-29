_: {
  xdg.configFile = {
    # ML4W waybar replica (theme: ml4w-glass-center)
    "waybar/config.jsonc".source = ./content/config.jsonc;
    "waybar/style.css".source = ./content/style.css;
    "waybar/colors.css".source = ./content/colors.css;
    "waybar/assets/ml4w-icon.svg".source = ./content/assets/ml4w-icon.svg;

    # modules.d/* — individual module definitions (config.jsonc includes them)
    "waybar/modules.d/appmenu.jsonc".source = ./content/modules.d/appmenu.jsonc;
    "waybar/modules.d/backlight.jsonc".source = ./content/modules.d/backlight.jsonc;
    "waybar/modules.d/battery.jsonc".source = ./content/modules.d/battery.jsonc;
    "waybar/modules.d/bluetooth.jsonc".source = ./content/modules.d/bluetooth.jsonc;
    "waybar/modules.d/cliphist.jsonc".source = ./content/modules.d/cliphist.jsonc;
    "waybar/modules.d/clock.jsonc".source = ./content/modules.d/clock.jsonc;
    "waybar/modules.d/empty.jsonc".source = ./content/modules.d/empty.jsonc;
    "waybar/modules.d/exit.jsonc".source = ./content/modules.d/exit.jsonc;
    "waybar/modules.d/hardware.jsonc".source = ./content/modules.d/hardware.jsonc;
    "waybar/modules.d/hypridle.jsonc".source = ./content/modules.d/hypridle.jsonc;
    "waybar/modules.d/hyprshade.jsonc".source = ./content/modules.d/hyprshade.jsonc;
    "waybar/modules.d/keyboard.jsonc".source = ./content/modules.d/keyboard.jsonc;
    "waybar/modules.d/ml4w-welcome.jsonc".source = ./content/modules.d/ml4w-welcome.jsonc;
    "waybar/modules.d/network.jsonc".source = ./content/modules.d/network.jsonc;
    "waybar/modules.d/nowplaying.jsonc".source = ./content/modules.d/nowplaying.jsonc;
    "waybar/modules.d/powerprofiles.jsonc".source = ./content/modules.d/powerprofiles.jsonc;
    "waybar/modules.d/pulseaudio.jsonc".source = ./content/modules.d/pulseaudio.jsonc;
    "waybar/modules.d/settings.jsonc".source = ./content/modules.d/settings.jsonc;
    "waybar/modules.d/tools.jsonc".source = ./content/modules.d/tools.jsonc;
    "waybar/modules.d/tray.jsonc".source = ./content/modules.d/tray.jsonc;
    "waybar/modules.d/updates.jsonc".source = ./content/modules.d/updates.jsonc;
    "waybar/modules.d/window.jsonc".source = ./content/modules.d/window.jsonc;
    "waybar/modules.d/workspaces.jsonc".source = ./content/modules.d/workspaces.jsonc;

    # matugen: Material You colors from the wallpaper (read-only inputs,
    # output lands in ~/.cache/waybar/matugen-colors.css via style.css @import)
    "waybar/matugen/config.toml".source = ./content/matugen-config.toml;
    "waybar/matugen/colors.css".source = ./content/matugen-colors.css;

    # Helper scripts referenced by the waybar modules (need the exec bit)
    "waybar/scripts/check-updates.sh" = {
      source = ./content/scripts/check-updates.sh;
      executable = true;
    };
    "waybar/scripts/cliphist.sh" = {
      source = ./content/scripts/cliphist.sh;
      executable = true;
    };
    "waybar/scripts/hypridle.sh" = {
      source = ./content/scripts/hypridle.sh;
      executable = true;
    };
    "waybar/scripts/nowplaying.sh" = {
      source = ./content/scripts/nowplaying.sh;
      executable = true;
    };
    "waybar/scripts/toggle-hyprsunset.sh" = {
      source = ./content/scripts/toggle-hyprsunset.sh;
      executable = true;
    };
  };
}
