{
  self,
  lib,
  pkgs,
  config,
  ...
}: {
  imports = [
    ./overlays
    ./zram.nix
    ./packages
    ./home
    ./sops.nix
    ./sshd.nix
    ./firewall.nix
  ];

  networking = {
    networkmanager.enable = true;
    timeServers = [
      "ntp.aliyun.com"
      "ntp.tuna.tsinghua.edu.cn"
      "0.nixos.pool.ntp.org"
    ];
  };

  time.timeZone = "Asia/Shanghai";

  services = {
    xserver.enable = true;
    displayManager.sddm.enable = true;
    desktopManager.plasma6.enable = true;
    power-profiles-daemon.enable = true; # enable power profile switching
    logind.settings.Login = {
      IdleAction = "ignore"; # disable idle actions (no poweroff, no suspend, no hibernate)
      HandlePowerKey = "suspend"; # suspend when the power button is pressed
    };
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      extraConfig.pipewire."99-no-x11-bell" = {
        # libpipewire-module-x11-bell touches the X display from PipeWire; when the
        # X server goes away (e.g. Hyprland session exit) it crashes PipeWire with a
        # SIGSEGV, which then kicks off a recursive drkonqi-coredump-launcher storm
        # while no display server is up yet. X11 is not used here (Wayland only).
        #
        # The section key must be the flat "context.properties" (PipeWire's own
        # relaxed-JSON notation). With a nested { context.properties = ...; } the
        # pretty-printed file is loaded but the section is never matched (verified
        # on PipeWire 1.6.6), so the module would still be loaded.
        "context.properties" = {
          "module.x11.bell" = false;
        };
      };
    };
    blueman.enable = true;
  };

  # DrKonqi's coredump launcher is a Qt GUI app. It is socket-activated by the
  # system-wide drkonqi-coredump-processor for every core dump, including ones
  # produced while no compositor is running (e.g. in the gap between a Hyprland
  # exit and the Plasma login). With no display server, Qt cannot load a QPA
  # plugin and qFatal()s -> abort -> core dump -> another launcher -> ... (~25
  # core dumps per session switch). Any Wayland-native app that dies with its
  # compositor can start this storm, so disabling individual triggers (see the
  # x11-bell fix above) only helps for that one trigger.
  #
  # Only launch DrKonqi when a Wayland socket actually exists. Skipped starts are
  # silent and do not leave a failed unit behind; crashes from the gap are not
  # lost either: drkonqi-coredump-pickup.service replays them once Plasma is up.
  #
  # NB: the path must be a literal absolute path. ConditionPathExistsGlob= does
  # not expand specifiers (%t/%U/%u) and systemd refuses to start the unit if the
  # path is not absolute, so a specifier there would break DrKonqi entirely.
  #
  # NB: overrideStrategy must be the explicit "asDropin". The default
  # "asDropinIfExists" only looks for a same-named unit in /etc/systemd/user,
  # but the upstream unit lives in /run/current-system/sw/share/systemd/user
  # (via systemd.packages), so auto-detection would not find it and emit a
  # *complete* unit that shadows the upstream one (losing ExecStart etc.).
  systemd.user.units."drkonqi-coredump-launcher@.service" = {
    overrideStrategy = "asDropin";
    text = lib.mkIf config.services.desktopManager.plasma6.enable ''
      [Unit]
      ConditionPathExistsGlob=/run/user/${toString config.users.users.zhaochanglong.uid}/wayland-*
    '';
  };

  # Enable PipeWire
  security.rtkit.enable = true;

  powerManagement.cpuFreqGovernor = "performance"; # force the CPU governor to performance

  # Fonts configuration
  fonts.fontconfig = {
    enable = true;
    defaultFonts = {
      emoji = ["Noto Color Emoji"];
      monospace = [
        "Sarasa Mono SC"
        "Noto Sans Mono CJK SC"
      ];
      sansSerif = [
        "Sarasa Term SC"
        "Noto Sans CJK SC"
      ];
      serif = ["Noto Serif CJK CJK"];
    };
    antialias = true;
    hinting.enable = true;
    subpixel.lcdfilter = "default";
  };

  fonts.packages = with pkgs; [
    wqy_microhei
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    sarasa-gothic
    corefonts
    nerd-fonts.fira-code
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
    nerd-fonts.hack
    nerd-fonts.noto
  ];

  # Input Method
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = with pkgs; [
      qt6Packages.fcitx5-chinese-addons
      fcitx5-rime
      qt6Packages.fcitx5-configtool
      fcitx5-gtk
      fcitx5-material-color
    ];
  };

  programs.zsh.enable = true;
  programs._1password.enable = true;

  environment.variables = {
    GTK_IM_MODULE = lib.mkForce "";
    QT_IM_MODULE = lib.mkForce "";
  };

  # Define a user account.
  users.users.zhaochanglong = {
    isNormalUser = true;
    uid = 1000; # pinned so it can be referenced at eval time (e.g. in unit conditions); matches the UID already allocated
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
      "dialout"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP5M2RGhIG1CslAdzx+1xcOFiAgJhw0FKFqhe/Wkm1qZ"
    ];
  };

  nixpkgs.config.allowUnfree = true;

  nix = {
    channel.enable = false;
    gc = {
      automatic = true;
      persistent = true;
      dates = "02:00";
      options = "--delete-older-than 30d";
    };
    optimise.automatic = true;
    package = pkgs.lixPackageSets.stable.lix;
    settings = {
      auto-optimise-store = true;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      # Own cachix cache first: CI pushes every path cache.nixos.org
      # doesn't already serve (see .github/workflows/ci.yml). The NixOS
      # default (cache.nixos.org) is appended after by nixpkgs' mkAfter.
      substituters = [
        "https://itsmyowninvention.cachix.org"
      ];
      trusted-public-keys = [
        "itsmyowninvention.cachix.org-1:2jQNzmiDJrru2Z8gMKUYzCE7DOzu8MHD8j3gHGbDqcM="
      ];
    };
  };

  system.stateVersion = "25.11";
}
