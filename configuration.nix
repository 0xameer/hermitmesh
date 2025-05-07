{ inputs, unstable, lib, config, pkgs, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./sys/docker-compose.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  nix.extraOptions = ''
    keep-outputs = true
    keep-derivations = true
  '';
  #ping remote gues with Offline host
  # nix.settings.flake-registry = ""
  #     Use flakes as much as possible as apparently they do a better job at caching
  #     While offline make use of --no-build-nix if there is a problem to disables building a new Nix

  nix.settings = {
    #use-xdg-base-directories = true;
    experimental-features = "nix-command flakes";
    #access-tokens = github.com=
    auto-optimise-store = true;
    trusted-users = [ "root" "xameer" ];
    cores = 10; # don't use all available CPUs
    max-jobs = 40; # number of jobs (builds) in parallel
    substituters = [ "https://watersucks.cachix.org" ];
    trusted-public-keys = [
      "watersucks.cachix.org-1:6gadPC5R8iLWQ3EUtfu3GFrVY7X6I4Fwz/ihW25Jbv8="
    ];
    #substituters = [ "https://nix-on-droid.cachix.org" ];
    # trusted-public-keys = [
    #   "nix-on-droid.cachix.org-1:56snoMJTXmE7wm+67YySRoTY64Zkivk9RT4QaKYgpkE=" # <---
    # ];
  };

  networking.hostName = "thinkpad"; # Define your hostname.
  networking.wireless = { enable = false; };

  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Kolkata";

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

  services.xserver = {
    layout = "us";
    xkbVariant = "";
  };

  #services.printing.enable = true;

  hardware.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  #users.groups.docker.members = [ "xameer" ];
  users.users.xameer = {
    isNormalUser = true;
    description = "xameer";
    extraGroups = [ "networkmanager" "wheel" "video" "docker" ];
    packages = with pkgs;
      [
        firefox
        #  thunderbird
      ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  environment.shellInit = let
    allDicts = pkgs.buildEnv {
      name = "all-dictionaries";
      paths = builtins.attrValues pkgs.aspellDicts;
      pathsToLink = [ "/lib" ];
    };
  in ''export ASPELL_CONF="dict-dir ${allDicts}/lib/aspell"'';
  environment.etc."ssl/certs/mozilla.crt" = {
    source = pkgs.fetchurl {
      url = "http://curl.haxx.se/ca/cacert.pem";
      sha256 = "o/Mowh453dHyvhzqQ6wN7IGeqiCpBCXX2pAaEVMbOqU=";
    };
    mode = "444";
  };

  environment.etc."aspell.conf".text = ''
    dict-dir ${pkgs.aspellWithDicts (ps: with ps; [ en ])}/lib/aspell
  '';
  environment.extraInit = ''
    export PATH="$HOME/.local/bin:$PATH"
  '';
  environment.localBinInPath = true;

  environment.systemPackages = with pkgs; [
    (aspellWithDicts (ps: with ps; [ cs en ]))
    unstable.enchant
    nixfmt
    nix-prefetch-docker
    skopeo
    pass
    wander
    docker-compose
    inputs.ddnPkg.packages.${system}.default
    #it-nomad
    #nputs.nix-inspect.packages.${system}.default
    zsh-you-should-use
    pass-wayland
    oath-toolkit
    python311Full
    pipx
    gcc
    python311Packages.setuptools
    direnv
    inputs.compose2nix.packages.x86_64-linux.default
  ];
  programs.extra-container.enable = true;
  programs.nix-ld.enable = true;

  programs.nix-ld.libraries = with pkgs;
    [

      # Add any missing dynamic libraries for unpackaged programs

      # here, NOT in environment.systemPackages

    ];
  programs.mosh = {
    enable = true;
    openFirewall = true;
    #withUtemper = true;
  };
  # for nix buo;d machines

  programs.zsh.enable = true;
  programs.starship.enable = true;
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;

  # Basic #
  # env | grep SSH.
  #  xprop _NET_WM_PID | sed 's/_NET_WM_PID(CARDINAL) = //'

  environment.etc."containers/registries.conf".text = lib.mkDefault ''
    [registries.search]
    registries = ['docker.io']
  '';
  virtualisation.containers.enable = true;
  virtualisation = {
    podman = {
      enable = true;
      # Create a `docker` alias for podman, to use it as a drop-in replacement
      #dockerCompat = true;
      # Required for containers under podman-compose to be able to talk to each other.
      defaultNetwork.settings.dns_enabled = true;
    };
  };

  users.users.qluser = {
    isNormalUser = true;
    extraGroups = [ "podman" ];
  };
  users.groups.docker.members = [ "qluser" "xameer" ];

  # services.postgresql = {
  #   enable = true;
  #   #package = pkgs.postgresql_15;
  #   enableTCPIP = true;
  #   ensureDatabases = [ "example" ];
  #   # first create certfile server.crt
  #   settings = { ssl = false; };
  #   #default
  #   # port = 5432;
  #   identMap = ''
  #     # ArbitraryMapName systemUser DBUser
  #        superuser_map      root      postgres
  #        superuser_map      postgres  postgres
  #        # Let other names login as themselves
  #        superuser_map      /^(.*)$   \1
  #   '';
  #   authentication = pkgs.lib.mkOverride 10 ''
  #     #...
  #     #type database DBuser origin-address auth-method
  #     local all       all     trust
  #     # ipv4
  #     host  all      all     127.0.0.1/32   trust
  #     # ipv6
  #     host all       all     ::1/128        trust
  #   '';
  #   initialScript = pkgs.writeText "backend-initScript" ''
  #     CREATE ROLE nixcloud WITH LOGIN PASSWORD 'nixcloud' CREATEDB;
  #     CREATE DATABASE nixcloud;
  #     GRANT ALL PRIVILEGES ON DATABASE nixcloud TO nixcloud;
  #   '';
  # };

  system.activationScripts = {
    postgresqlMkdir = {
      text = "mkdir -p /run/postgresql && chmod o+w /run/postgresql";
      deps = [ ];
    };
  };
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

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?

}
