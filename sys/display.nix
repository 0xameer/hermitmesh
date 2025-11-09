{ config, lib, pkgs, modulesPath, ... }:

# test try wlr portal

{

  nixpkgs.config.nvidia.acceptLicense = true;
  boot = {
    kernelPackages = pkgs.linuxPackages_6_12;
    kernelParams = [
      "quiet"
      "nvidia-drm.modeset=1"
      "modprobe.blacklist=nouveau"
      "intel_iommu=on"
    ];

    #extraModulePackages = [ config.boot.kernelPackages.nvidia_x11 ];
  };

  hardware = {
    intel-gpu-tools.enable = true;
    pulseaudio.enable = false;
    opengl = {
      enable = true;
      #driSupport = true;
      driSupport32Bit = true;
      #setLdLibraryPath = true;
      extraPackages = with pkgs; [
        mesa

        intel-media-driver
        libvdpau-va-gl
      ];
    };

    graphics = {
      enable = true;
      extraPackages = with pkgs; [ intel-media-driver ];
    };
    nvidia = {
      modesetting.enable = true;
      #drm.enable = true;
      open = false; # Quadro P1000 needs proprietary driver
      powerManagement.enable = false;
      package = config.boot.kernelPackages.nvidiaPackages.beta;
      prime = {
        offload.enable = true;
        intelBusId = "PCI:0:2:0";
        nvidiaBusId = "PCI:1:0:0";
      };
    };
  };

  programs.xwayland.enable = true; # xWayland support for x11 apps.

  services = {
    xserver = {
      enable = true;
      layout = "us";
      xkbVariant = "";
      displayManager.gdm.enable = true;
      desktopManager.gnome.enable = true;
      videoDrivers = [ "nvidia" ];
    };
  };

  programs.wayfire = {
    enable = false;
    plugins = with pkgs.wayfirePlugins; [
      wf-shell # panel + background
      wayfire-plugins-extra
      wcm
      wwp-switcher

      # grim
      # slurp
    ];

  };

  # ---- Ly Display Manager ----
  services.displayManager.ly =

    {
      enable = false;
      package = pkgs.ly; # TUI -- zig -- https://codeberg.org/AnErrupTion/ly
      #x11Support = true;
      settings = {

        # allow_empty_password = false; # dangerous?
        animation = "colormix"; # "doom", "matrix", "colormix"
        animation_timeout_sec = 300; # 5 minutes
        auth_fails = 3; # special animation looks broken?
        bg = "0x02000000";
        # bigclock = "en"; # enlarges the clock -- may not work with some fonts?
        # blank_box = false; # transparent
        border_fg = "0x01FFFFFF";
        box_title = "null"; # text above the box
        clear_password = true;
        clock = "%B, %A %d @ %H:%M:%S";
        colormix_col1 = "0x08FF0000";
        colormix_col2 = "0x0800FF00";
        colormix_col3 = "0x080000FF";
        default_input = "password";
        error_bg = "0x02000000";
        error_fg = "0x01FF0000";
        fg = "0x01FFFFFF";
        hide_borders = true;
        hide_version_string = true; # doesnt work?
        hide_key_hints = true;
        initial_info_text = "null"; # hostname
        # input_len = 69;
        lang = "en";
        load = true;
        margin_box_h = 0;
        margin_box_v = 0;
        min_refresh_delta = 100; # milliseconds -- default=5
        # numlock = true;
        save = true;
        text_in_center = false; # ugly
        tty = 4; # broken? -- could help with UWSM sessions
        # vi_default_mode = "insert";
        # vi_mode = true;
        # ...
      };
    };
  #systemd.services."getty@tty4".enable = false;

  # ---- Portals (Wayland / X11 integration) ----

  # ---- Audio / Multimedia ----

  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    configPackages = [ pkgs.gnome-session ];
    config.common = {
      "org.freedesktop.impl.portal.FileChooser" = "gtk";
      "org.freedesktop.impl.portal.Screencast" = "gnome";
      "org.freedesktop.impl.portal.Settings" = "gnome";
      default = [ "gtk" "gnome" ];
    };
    extraPortals = with pkgs; [
      xdg-desktop-portal-wlr
      xdg-desktop-portal-gtk
      xdg-desktop-portal
      xdg-desktop-portal-gnome
    ];
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  # test for stray xsession runtime xdg path errs as these re not collected as grabage
  # redundant after logind
  # systemd.tmpfiles.rules =
  #   [ "d /run/user 0755 root root -" "d /run/user/1000 0700 xameer users -" ];
  # persist
  #   systemd.tmpfiles.rules = [
  #   "d /persist/rootfs/etc/ 0777 root root -" # for persist changed user password
  # ];
  # live session manager
  # services.logind = {
  #   # Built-in option, equivalent to KillUserProcesses=yes
  #   killUserProcesses = true;

  #   # Additional runtime and power management tweaks
  #   extraConfig = ''
  #     RuntimeDirectorySize=4G
  #     RemoveIPC=yes

  #   '';
  # };
  # battery status
  services.upower = {
    enable = true;
    percentageLow = 40;
    percentageCritical = 20;
    percentageAction = 8;
    allowRiskyCriticalPowerAction = true;
    criticalPowerAction = "Hibernate";
  };

  environment = {
    systemPackages = with pkgs; [
      busybox
      ly
      mesa
      virtualgl
      libva-utils
      wayland
      wayland-utils
      vulkan-tools
      xdg-desktop-portal
      xdg-desktop-portal-gtk
    ];
    sessionVariables = {
      tailscaleAuth =
        "$(${pkgs.coreutils}/bin/cat ${config.age.secrets.tailscale-key.path})";
      # Core session type handled by GDM but harmless to keep
      XDG_SESSION_TYPE = "wayland";
      # Toolkit backends
      GDK_BACKEND = "wayland,x11";
      QT_QPA_PLATFORM = "wayland;xcb";
      MOZ_ENABLE_WAYLAND = "1";
      # Hardware acceleration \u2014 NVIDIA only
      LIBVA_DRIVER_NAME = "vdpau"; # VA-API \u2192 VDPAU bridge
      VDPAU_DRIVER = "nvidia"; # VDPAU backend for NVIDIA
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      GBM_BACKEND =
        "nvidia-drm"; # GBM implementation used by Wayland compositors
    };

  };

  programs.zsh.enable = true;

  hardware.nvidia.forceFullCompositionPipeline = true;

  # system.stateVersion = "25.05";
}
