{pkgs, ...}: {
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    withUWSM = true;
  };

  environment.systemPackages = with pkgs; [
    hyprlauncher
    hyprlock
    hypridle
    waybar
    rofi
    matugen # Material You colors for the rofi launcher + waybar (from the wallpaper)
    grim
    slurp
    wl-clipboard
    cliphist
    swayosd
    playerctl # waybar now-playing module (ML4W)
    jq # waybar update checker
    brightnessctl # waybar backlight module
    networkmanagerapplet # nm-applet tray + nmtui (waybar network module)
  ];
}
