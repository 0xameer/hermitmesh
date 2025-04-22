# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  imports = [ # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./tailscale.nix
    ./podman.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  nix.settings = {
    #use-xdg-base-directories = true;
    experimental-features = "nix-command flakes";
    #access-tokens = github.com= 
    auto-optimise-store = true;
    trusted-users = [ "root" "xameer" ];
    cores = 10; # don't use all available CPUs
    max-jobs = 40; # number of jobs (builds) in parallel
    #substituters = [ "https://nix-on-droid.cachix.org" ];
    # trusted-public-keys = [
    #   "nix-on-droid.cachix.org-1:56snoMJTXmE7wm+67YySRoTY64Zkivk9RT4QaKYgpkE=" # <---
    # ];
  };
  virtualisation.vmVariant = {
    # for systemd services for packages vs uid/gid for persistent store
    # users.users.nixosvmtest.isSystemUser = true;

    # following configuration is added only when building VM with build-vm
    users.users.root.initialPassword = "root";
    virtualisation.cores = 20;
  };

  networking.hostName = "nixos"; # Define your hostname.
  networking.wireless = {
  enable = false;
  
  };
  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Kolkata";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_IN";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;
  services.tailscale.enable = true;

  # Enable the GNOME Desktop Environment.
  services.xserver.displayManager.gdm.enable = true;
  services.xserver.desktopManager.gnome.enable = true;

  # askpass and zsh

  

  #  services.xserver = {

  #   # Don't install feh into systemPackages
  #   # refs <nixpkgs/nixos/modules/services/x11/desktop-managers>
  #   desktopManager.session = mkForce [];

  #   enable = true;
  #   display = 11;
  #   tty = 11;

  #   synaptics = {
  #     enable = true;
  #     twoFingerScroll = true;
  #     accelFactor = "0.035";
  #   };
  # };

  # Configure keymap in X11
  services.xserver = {
    layout = "us";
    xkbVariant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  # sound.enable = true;
  hardware.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.xameer = {
    isNormalUser = true;
    description = "xameer";
    extraGroups = [ "networkmanager" "wheel" "video" "libvirtd" ];
    packages = with pkgs;
      [
        firefox
        #  thunderbird
      ];
  };

  # Enable automatic login for the user.
  # services.xserver.displayManager.autoLogin.enable = true;
  # services.xserver.displayManager.autoLogin.user = "xameer";

  # Workaround for GNOME autologin: https://github.com/NixOS/nixpkgs/issues/103746#issuecomment-945091229
  # systemd.services."getty@tty1".enable = false;
  # systemd.services."autovt@tty1".enable = false;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    #  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    #  wget
    nixfmt
    pass
    zsh-you-should-use
    pass-wayland
    oath-toolkit
    python311Full
    pipx
    gcc
    python311Packages.setuptools
    direnv
  ];
  programs.zsh.enable = true;
  programs.starship.enable = true;
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;

  # List services that you want to enable:

  # Basic #
  # env | grep SSH.
  #  xprop _NET_WM_PID | sed 's/_NET_WM_PID(CARDINAL) = //'
  services.openssh.enable = true;
  programs.git.enable = true;
  services.emacs.enable = true;
  #services.tailscale.enable = true;
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-gnome3;
    enableSSHSupport = true;
  };
  programs.gnupg.package = pkgs.gnupg.override {
    pinentry = pkgs.pinentry-gnome3;
    guiSupport = false;
  };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?

}
