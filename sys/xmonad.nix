# Configuration for my xmonad desktop requirements

{ config, pkgs, ... }:

{

  services.xserver.windowManager = {
    # Open configuration for the window manager.
    xmonad.enable = true; # Enable xmonad.
    xmonad.enableContribAndExtras = true; # Enable xmonad contrib and extras.
    xmonad.extraPackages = hpkgs: [
      # Open configuration for additional Haskell packages.
      hpkgs.xmonad-contrib # Install xmonad-contrib.
      hpkgs.xmonad-extras # Install xmonad-extras.
      hpkgs.xmonad # Install xmonad itself.
    ];
    #default = "xmonad"; # Set xmonad as the default window manager.
  };

  services.udisks2.enable = true; # Enable udisks2.
  services.devmon.enable = true; # Enable external device automounting.

  # Install other packages that I require to be used with xmonad.
  environment.systemPackages = with pkgs; [
    dmenu # A menu for use with xmonad
    feh # A light-weight image viewer to set backgrounds
    haskellPackages.libmpd # Shows MPD status in xmobar
    haskellPackages.xmobar # A Minimalistic Text Based Status Bar
    libnotify # Notification client for my Xmonad setup
    trayer # A system tray for use with xmonad
    xbrightness # X11 brigthness and gamma software control
    xcompmgr # X composting manager
    xorg.xrandr # CLI to X11 RandR extension
    xsettingsd # A lightweight desktop settings server
  ];

}
