{ config, pkgs, lib, ... }:

{
  imports = [
  #
  ];

  nixpkgs.config.allowUnfree = true;
  
  boot = {
    
    # this is the default version 
    #kernelPackages = pkgs.linuxPackages_6_12;
    kernelParams = [
    "quiet"
    "nvidia-drm.modeset=1"
    "modprobe.blacklist=nouveau"
          "intel_iommu=on"	
    ];
     extraModulePackages = [
      config.boot.kernelPackages.nvidiaPackages.stable
     # text mode 
      # or if you prefer an explicit version: config.boot.kernelPackages.nvidiaPackages.production
    ];
  };
 # tell boot to not wait for network
  systemd = {
    targets.network-online.wantedBy = pkgs.lib.mkForce []; # Normally ["multi-user.target"]
    services.NetworkManager-wait-online.wantedBy = pkgs.lib.mkForce []; # Normally ["network-online.target"]
  };

  # --- Hybrid GPU setup: Intel default, NVIDIA available for offload ---
  hardware = {
    opengl.enable = true;
    
    opengl.driSupport32Bit = true;
    opengl.extraPackages = with pkgs; [ mesa.drivers vaapiIntel libvdpau-va-gl ];

    nvidia = {
      modesetting.enable = true;
      powerManagement.enable = false;
      prime = {
        offload.enable = true;
        intelBusId = "PCI:0:2:0";
        nvidiaBusId = "PCI:1:0:0";
      };
       # Screen-tearing fix (full composition pipeline):
      forceFullCompositionPipeline = true;
      open = false;
      package = config.boot.kernelPackages.nvidiaPackages.stable; # defaults to stable 550.xx on 25.05 and works with the kernel there 
    };
  };

   services = {
    xserver = {
      enable = true;
      videoDrivers = [ "nvidia" ];
      displayManager.gdm = {
        enable = true;
        wayland = true;  # force X11 for stability with NVIDIA
        extraConfig = ''
          [daemon]
          WaylandEnable=false
        '';
      };
      desktopManager.gnome.enable = true;
    };
    };
    # make sure display-manager waits for logind
    systemd.services.display-manager.after = [ "systemd-logind.service" ];
    systemd.services.display-manager.wants = [ "systemd-logind.service" ];
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];
  };

services.pipewire = { enable = true; pulse.enable = true; };

# --- Environment and session variables ---
environment = {
systemPackages = with pkgs; [
wayland
wayland-utils
#vulkan-tools
mesa
glxinfo
#xdg-desktop-portal
#xdg-desktop-portal-gnome
#xdg-desktop-portal-gtk
nvidia-vaapi-driver
];

sessionVariables = {
 XDG_SESSION_TYPE = "wayland";
      QT_QPA_PLATFORM = "wayland;xcb";
      GDK_BACKEND = "wayland,x11";
      MOZ_ENABLE_WAYLAND = "1";
      GBM_BACKEND = "nvidia-drm";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      LIBVA_DRIVER_NAME = "nvidia";
};
};

# --- Zsh setup for hybrid offload helper ---
programs.zsh = {
enable = true;
interactiveShellInit = ''
      export __NV_PRIME_RENDER_OFFLOAD=1
      export __GLX_VENDOR_LIBRARY_NAME=nvidia
    '';
};

}
