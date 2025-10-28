# # wtf - its not a nixos module
## vm says hello
{ inputs
, sops
, nixgl
, unstable
, lib
, config
, lix-module
, pkgs
, callPackage
, ...
}:

{

  imports = [
    # Include the results of the hardware scan.
    # replace with inputs

    (inputs.nixopts-search + "/nix/module.nix")
    ./hardware-configuration.nix
    #./sys/host-rocker-switch.nix
    # ./sys/docker-compose.nix
    # ./sys/postgres.nix
    #./sys/battery.nix
    #./sys/syncthing-ci.nix
    inputs.nixos-hardware.nixosModules.lenovo-thinkpad-p52
    inputs.nixos-hardware.nixosModules.common-gpu-nvidia
    #inputs.windscribe-bin.nixosModules.default # Import the module
  ];

  # Bootloader
  boot.kernelParams = [
    #ipv6.disable = true;
    "nvidia-drm-modeset=1"
  ];

  #boot.loader.systemd-boot.netbootxyz.enable = true;
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = "1";
    "net.ipv6.conf.all.forwarding" = "1";
  };

  # boot.blacklistedKernelModules =
  #   [ "noveau" "nvidiafb" "nvidia-drm" "nvidia-uvm" "nvidia-modset" ];
  # test
  # boot.initrd.kernelModules = [
  #   "usbhid"
  #   "xhci_pci"
  #   "ehci_pci"
  # ];

  boot.kernelModules = [
    # "kvm-intel"
    # "usbhid"
    # "xhci_pci"
    # "ehci_pci"
    "bridge"
    "macvlan"
    "tap"
    "tun"
    "nbd"
    #"cpufreq_powersave"
    "loop"
    "atkbd"
    "ctr"
  ];
  # end of test
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  #nix.package = lib.lowPrio pkgs.lix;
  nix.extraOptions = ''
    keep-outputs = true
    keep-derivations = true
  '';
  #ping remote gues with Offline host
  # nix.settings.flake-registry = ""
  #     Use flakes as much as possible as apparently they do a better job at caching
  #     While offline make use of --no-build-nix if there is a problem to disables building a new Nix
  # to be used with vm
  nix.sshServe =
    let
      myKeys = pkgs.fetchurl {
        url = "https://github.com/0xameer.keys";
        sha256 = "nNDrcH7DOiJOgIE4dfjMkkL13JvOhqctDC95iMJcGRc=";
      };
    in
    {
      enable = true;
      keys = pkgs.lib.splitString "\n" (builtins.readFile myKeys);
    };

  nix.settings = {
    #use-xdg-base-directories = true;
    experimental-features = "nix-command flakes";
    #access-tokens = github.com=
    auto-optimise-store = true;
    trusted-users = [ "root" "xameer" ];
    cores = 10; # don't use all available CPUs
    max-jobs = 40; # number of jobs (builds) in parallel
    substituters = [
      "https://cache.nixos.org https://nixhelm.cachix.org"
      "https://watersucks.cachix.org"
      "https://cache.lix.systems"
    ];
    trusted-public-keys = [
      "watersucks.cachix.org-1:6gadPC5R8iLWQ3EUtfu3GFrVY7X6I4Fwz/ihW25Jbv8="
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY= nixhelm.cachix.org-1:esqauAsR4opRF0UsGrA6H3gD21OrzMnBBYvJXeddjtY="
      "cache.lix.systems:aBnZUw8zA7H35Cz2RyKFVs3H4PlGTLawyY5KRbvJR8o="
    ];
    #substituters = [ "https://nix-on-droid.cachix.org" ];
    # trusted-public-keys = [
    #   "nix-on-droid.cachix.org-1:56snoMJTXmE7wm+67YySRoTY64Zkivk9RT4QaKYgpkE=" # <---
    # ];
  };
  #networking.resolvconf.dnsExtensionMechanism = false;
  networking.hostName = "thinkpad"; # Define your hostname.
  networking.wireless = { enable = false; };

  networking.networkmanager.enable = true;
  #  services.wg-netmanager.enable = true;
  #networking.nameservers = [ "8.8.8.8" "9.9.9.9" ];
  time.timeZone = "Asia/Kolkata";

  i18n.defaultLocale = "en_IN";

  i18n.inputMethod = {
    enable = false;
    type = "ibus";
    ibus.engines = with pkgs.ibus-engines; [
      # Add your desired input engines here
      m17n
      uniemoji
      #lohit # For Hi
      # Add more engines as needed
    ];
  };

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
  programs.nbd.enable = true;
  # no concurrent or auto mounting of qcow for data consitency,intergrity amd  metadata
  virtualisation = {
    libvirtd = {
      enable = true;
      qemu.vhostUserPackages = with pkgs; [ virtiofsd ];
      # none of these re block devices
      qemu.verbatimConfig = ''
        cgroup_device_acl = [
          "/dev/null"
          "/dev/full"
          "/dev/zero"
          "/dev/random"
          "/dev/urandom"
          "/dev/ptmx"
          "/dev/kvm"
          "/dev/net/tun"
        ]
      '';

    };
  };

  # Add Virt-Manager makes simpler to explore actual configs.
  programs.virt-manager.enable = true;

  programs.dconf = {
    enable = true;
    # profiles.user = {
    #   databases = [{
    #     lockAll = true;
    #     settings = {
    #       # "org/maliit/keyboard/maliit" = {
    #       #   enabled-languages = "['de']";
    #       #   theme = "BreezeDark";
    #       # };
    #       # "org/gnome/desktop/wm/preferences" = { button-layout = ""; };
    #     };
    #   }];
    # };
  };
  # Enable the X11 windowing system.
  #security.pki.certificateFiles = [ "/etc/ssl/localcerts/mkcert-rootCA.pem" ];
  security.acme = {
    acceptTerms = true;
    defaults.email = "jasitis@gmail.com";
    # certs."xameer.duckdns.org" = {
    #   dnsProvider = "duckdns";
    #   environmentFile = "/home/xameer/clone/duckdns_token";
    #   group = "nginx";
    # };
  };
  services.freshrss = {
    enable = true;
    defaultUser = "xameer";
    #   passwordFile = "/run/secrets/freshrss";
    dataDir = "/var/lib/freshrss";
    #   baseUrl = "https://freshrss.localhost";
    database = { type = "sqlite"; };
    authType = "none";
    baseUrl = "http://localhost:8087";
    extensions = with pkgs.freshrss-extensions;
      [ youtube ] ++ [
        (pkgs.freshrss-extensions.buildFreshRssExtension {
          FreshRssExtUniqueId = "ThreePanesView";
          pname = "threepanesview";
          version = "1.14";
          src = pkgs.fetchFromGitLab {
            domain = "framagit.org";
            owner = "nicofrand";
            repo = "xextension-threepanesview";
            rev = "3863ec5e3c0acdc33f0378cb8985b20dc9c810b7";
            hash = "sha256-3dva36Wgia3/qJB1tH/7trja7KFY9DVrnCQwD6/dNPs=";
          };
        })
        # (pkgs.freshrss-extensions.buildFreshRssExtension {
        #   FreshRssExtUniqueId = "af_readability";
        #   pname = "af-readability";
        #   version = "1.14";
        #   src = pkgs.fetchFromGitHub {
        #     #domain = "github.com";
        #     owner = "Niehztog";
        #     repo = "freshrss-af-readability;
        #     rev = "65d4f6818c25febe93a760425601b91a874b7f92";
        #     hash = "";

      ];

  };

  # services.jellyfin = {
  #   enable = true;
  #   openFirewall = false;
  #   user = "xameer";
  # };
  # self hosting
  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    recommendedTlsSettings = true;

    virtualHosts = {
      # "config.nextcloud.hostName" = {
      #   listen = [{
      #     addr = "127.0.0.1";
      #     port = 8099;
      #   }];
      #};
      # fix dbtype
      # it worked
      # hoogle-server = {
      #   listen = [{
      #     addr = "127.0.0.1";
      #     port = 8080;
      #   }];
      #   serverName = "hoogle.thinkpad";
      # };
      #"jellyfin.home" = { locations."/".proxyPass = "http://127.0.0.1:8096"; };
      freshrss = {
        listen = [{
          addr = "127.0.0.1";
          port = 8087;
        }];
        serverName = "localhost";
      };
    };
  };

  # systemd.services.hoogle-server = {
  #   description = "Hoogle Server";
  #   after = [ "network.target" ];
  #   wantedBy = [ "multi-user.target" ];
  #   serviceConfig = {
  #     ExecStart =
  #       "${pkgs.haskellPackages.hoogle}/bin/hoogle server --port=8080";
  #     Restart = "always";
  #     RestartSec = "5s";
  #     Type = "simple";
  #     User = "xameer"; # replace with your user
  #   };
  #   enable = true;
  # };

  #Add Tailscale to your active programs.
  #  UDP-GRO-Forwarding
  # google who?

  services.whoogle-search = {
    enable = true;
    # port 5000
    extraEnv = {
      #WHOOGLE_PROXY_TYPE = "socks5h";
      #WHOOGLE_PROXY_LOC = "127.0.0.1:8320";
      WHOOGLE_CONFIG_COUNTRY = "US";
      WHOOGLE_CONFIG_LANGUAGE = "lang_en";
      WHOOGLE_CONFIG_SEARCH_LANGUAGE = "lang_en";
      WHOOGLE_CONFIG_THEME = "dark";
    };
  };
  #  age.secrets.vpn-preauth.file = ../secrets/vpn-preauth.age;
  services.tailscale = {
    enable = true;
    #    authKeyFile = config.age.secrets.vpn-preauth.path;
    #   extraUpFlags = [
    #   "--login-server=https://your-instance" # if you use a non-default tailscale coordinator
    #   "--accept-dns=false" # if its' a server you prolly dont need magicdns
    # ];
    #authKeyFile = "/run/secrets/tailscale_key";
    extraDaemonFlags = [ "--no-logs-no-support" ];
    useRoutingFeatures =
      "both"; # this could be: "none", "client", "server", "both".
  };
  # Set Tailscale UDP as they do not stick and I have not figured out how to make ethtool settings stick.
  services.tailscale.interfaceName =
    "tailscale0"; # Tailscale Exit Nodes expect a powerful modern CPU, this could hammer your CPU with enough traffic!
  # services.networkd-dispatcher = {
  #   enable = true;
  #   rules."50-tailscale" = {
  #     onState = [ "routable" ];
  #     script = ''
  #       "${pkgs.ethtool} NETDEV=$(ip -o route get 8.8.8.8 | cut -f 5 -d " ") | -K enp5s0 rx-udp-gro-forwarding on rx-gro-list off
  #     '';
  #   };
  # };

  # Enable th  GNOME Desktop Environment
  # xWayland support for x11 apps.
  programs.niri.enable = false;

  #services.displayManager = {
  #         defaultSession = "gdm+leftwm";
  #         session = [
  #           {
  #             manage = "window";
  #             name = "leftwm";
  #             start = ''
  #               start = ''
  #                leftwm &
  #               waitPID=$!
  #             '';
  #           }
  #           {
  #             manage = "window";
  #             name = "xmonad";
  #             start = ''
  #               xmonad &
  #               waitPID=$!
  #             '';
  #           }
  #         ];
  #         ...
  # };
  services.xserver.enable = true;
  programs.xwayland.enable = true;
  services.xserver.displayManager = {
    gdm = {
      enable = true;
      wayland = true;
    };
  };
  services.xserver.desktopManager.gnome.enable = true;

  # askpass and zsh

  services.xserver = {
    layout = "us";
    xkbVariant = "";
    videoDrivers = [ "nvidia" "intel" "modesetting" ];
  };
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    config.sway = { default = lib.mkForce [ "wlr" "gtk" ]; };

  };

  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    open = false;
    #nvdiaSettings = true;
    modesetting.enable = lib.mkDefault true;
    prime = {
      offload.enable = true; # or sync.enable = true
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };
  hardware.opengl = {
    enable = true;
    # try with nixgl
    package = pkgs.mesa;
    # includes software rendering drivers like swrast
    extraPackages = with pkgs; [ libvdpau-va-gl ];

  };
  hardware.graphics.extraPackages = with pkgs;
    [
      intel-media-driver
      # NVIDIA is enabled by the NixOS NVIDIA hardware module.
    ];

  # hardware.nvidia.prime = {
  #   sync.enable = true;
  #   offload = {
  #     enable = false;
  #     #enableOffloadCmed = false;
  #   };
  #   intelBusId = "PCI:0:2:0";
  #   nvidiaBusId = "PCI:1:0:0";
  # };
  hardware.graphics.enable = true;
  hardware.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  #users.groups.docker.members = [ "xameer" ];
  # users.groups.podman = {
  #   gid = 10;
  #   members = [ "xameer" ];
  # };
  # users = {
  #   groups.podman = { gid = 31000; };
  #   users.podman = {
  #     uid = 31000;
  #     linger = false;
  #     group = "podman";
  #     home = "/home/podman";
  #     createHome = true;
  #     subUidRanges = [{
  #       count = 65536;
  #       startUid = 615536;
  #     }];
  #     subGidRanges = [{
  #       count = 65536;
  #       startGid = 615536;
  #     }];
  #   };
  # };
  users.defaultUserShell = lib.mkForce pkgs.zsh;
  users.users.nginx.extraGroups = [ "acme" ];
  # users.groups.podman = {
  #   gid = 972;
  #   members = [ "xameer" ];
  # };

  users.users.xameer = {
    isNormalUser = true;
    shell = lib.mkForce pkgs.zsh;
    description = "xameer";
    extraGroups =
      [ "networkmanager" "wheel" "video" "libvirtd" "libvirt" "qemu-libvirtd" ];

    packages = with pkgs;
      [
        firefox
        #  thunderbird
      ];
  };

  # Allow unfree packages
  nixpkgs.config = {
    allowUnfree = true;
    #cudaSupport = true;
    permittedInsecurePackages =
      [ "python3.12-apache-airflow-2.7.3" "jitsi-meet-1.0.8043" ];
    # set true for building non- x86_64-lunux pkgs
    allowUnsupportedSystem = false;

  };

  # services.keyd = {
  #   enable = true;
  # };

  # # Optional, but makes sure that when you type the make palm rejection work with keyd
  # # https://github.com/rvaiya/keyd/issues/723
  # environment.etc."libinput/local-overrides.quirks".text = ''
  #   [Serial Keyboards]
  #   MatchUdevType=keyboard
  #   MatchName=keyd virtual keyboard
  #   AttrKeyboardIntegration=internal
  # '';
  # Exclude Core Apps From Being Installed.
  environment.variables = {
    NIX_SSL_CERT_FILE = "/etc/ssl/certs/ca-bundle.crt";
    SSL_CERT_FILE = "/etc/ssl/certs/ca-bundle.crt";
    CURL_CA_BUNDLE = "/etc/ssl/certs/ca-bundle.crt";
    GIT_SSL_CAINFO = "/etc/ssl/certs/ca-bundle.crt";
    PKG_CONFIG_PATH = "${pkgs.openssl_3}/lib/pkgconfig";

  };

  environment.gnome.excludePackages = (with pkgs; [
    atomix # puzzle game
    cheese # webcam tool
    epiphany # web browser
    evince # document viewer
    geary # email reader
    gedit # text editor
    #gnome-characters
    gnome-music
    gnome-photos
    gnome-maps
    gnome-calculator
    gnome-contacts
    gnome-text-editor
    gnome-calendar # Exclude the GNOME Calendar
    gnome-weather # Exclude GNOME Weather
    #gnome-terminal
    gnome-tour
    hitori # sudoku game
    iagno # go game
    tali # poker game
    totem # video player
  ]);
  environment.shellInit =
    let
      allDicts = pkgs.buildEnv {
        name = "all-dictionaries";
        paths = builtins.attrValues pkgs.aspellDicts;
        pathsToLink = [ "/lib" ];
      };
    in
    ''export ASPELL_CONF="dict-dir ${allDicts}/lib/aspell"'';
  environment.etc."ssl/certs/mozilla.crt" = {
    source = pkgs.fetchurl {
      url = "http://curl.haxx.se/ca/cacert.pem";
      sha256 = "o/Mowh453dHyvhzqQ6wN7IGeqiCpBCXX2pAaEVMbOqU=";
    };
    mode = "444";
  };

  environment.etc."aspell.conf".text = ''
    dict-dir ${
      pkgs.aspellWithDicts (ps: with ps; [ en-science en-computers hi en ])
    }/lib/aspell
  '';
  environment.extraInit = ''
    export PATH="$HOME/.local/bin:$PATH"
  '';
  environment.localBinInPath = true;
  environment.sessionVariables = {
    XDG_RUNTIME_DIR = "/run/user/${toString config.users.users.xameer.uid}";

  };

  environment.systemPackages = with pkgs;
    [
      (aspellWithDicts (ps: with ps; [ cs en ]))
      (python3.withPackages
        (ps: with ps; [ jedi-language-server epc python-lsp-server pybindgen ]))
      unstable.enchant
      nixfmt
      slurp
      grim
      gnomeExtensions.appindicator
      gnomeExtensions.battery-health-charging
      toybox
      curlWithGnuTls
      mkcert
      hping
      #step-ca
      tlsrpt-reporter
      openssl_3
      pkg-config
      sysprof
      fastfetch
      multimarkdown
      nix-index
      nix-doc
      #fails to buil despite allowing
      #unstable.python312.apache-airflow-2.7.3
      osquery
      (builtins.getFlake "github:vst/opsops").packages.x86_64-linux.default
      #(builtins.getFlake "github:cachix/secretspec").packages.x86_64-linux.default
      dbus
      simpleDBus
      pkg-config
      #vllm
      #snowflake-connector-python
      #gnomeExtensions.appindicator

      toybox
      lshw-gui
      powertop
      s-tui
      nix-prefetch-docker
      skopeo
      #apache-airflow
      cached-nix-shell
      #websurfx
      agate
      pass
      trivy
      ethtool
      networkd-dispatcher
      wander
      docker-compose
      inputs.ddnPkg.packages.${system}.default
      #it-nomad

      # docker-image-x86_64-linux = pkgs.pkgsCross.x86_64-linux.callPackage ./nix/docker-connector.nix { };
      #ublish-docker-image = pkgs.callPackage ./scripts/publish-docker-image.nix {
      #   docker-images = [
      #     docker-image-aarch64-linux
      #     docker-image-x86_64-linux
      #   ];
      # };

      zsh-you-should-use
      pass-wayland
      oath-toolkit
      python311Full
      pipx
      gcc
      sqlite
      python311Packages.setuptools
      direnv
      inputs.compose2nix.packages.x86_64-linux.default
    ] ++ [ config.boot.kernelPackages.cpupower ];
  programs.localsend.enable = true;
  programs.localsend.openFirewall = true;
  #programs.extra-container.enable = true;
  services.greetd = {
    enable = false;
    settings = {
      default_session = {
        command = "${pkgs.greetd.tuigreet}/bin/tuigreet --time --cmd sway";
        user = "greeter";
      };
    };
  };
  #  programs.nbd.enable = true;
  programs.sway = {
    enable = false;
    wrapperFeatures = {
      base = true;
      gtk = true;
    };

    extraOptions = [ "--unsupported-gpu" ];
    extraSessionCommands = ''
      export MOZ_ENABLE_WAYLAND=1
      export QT_QPA_PLATFORM=wayland
      export QT_WAYLAND_DISABLE_WINDOWDECORATION="1"
      export SDL_VIDEODRIVER=wayland
      export XDG_CURRENT_DESKTOP="sway"
      export XDG_SESSION_TYPE="wayland"
      export _JAVA_AWT_WM_NONREPARENTING=1
      export GBM_BACKEND=nvidia-drm
      export GBM_BACKENDS_PATH=/etc/gbm
      export __GLX_VENDOR_LIBRARY_NAME=nvidia
      export WLR_NO_HARDWARE_CURSORS=1
    '';
  };
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    hadoop
    zlib
    dbus
    simpleDBus
    openssl
    stdenv.cc.cc
  ];
  # fix interface names
  # programs.captive-browser = {
  #   enable = true;
  #   # after plugging router
  #   #bindInterface = true;
  #   #interface = "wlp2s0";
  # };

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

  # environment.etc."containers/registries.conf".text = lib.mkDefault ''
  #   [registries.search]
  #   registries = ['docker.io']
  # '';
  virtualisation.containers.enable = true;

  virtualisation.docker = {
    enable = true;
    extraPackages = [ pkgs.openssh ];
    # daemon.settings = {
    #   fixed-cidr-v6 = "fd00::/80";
    #   ipv6 = true;
    # };
  };
  # virtualisation.docker.rootless = {
  #   enable = true;
  #   package = pkgs.docker_26;
  #   setSocketVariable = true;
  # };
  system.activationScripts = {
    postgresqlMkdir = {
      text = "mkdir -p /run/postgresql && chmod o+w /run/postgresql";
      deps = [ ];
    };
  };

  # services.waagent.enable = true;
  # services.waagent.provisioning.enable = true;
  # services.waagent.resourceDisk.format = "ext4";
  # services.waagent.resourceDisk.mountPoint = "/mnt/data";
  # services.k3s = {
  #   enable = true;
  #   serverAddr = "https://srv-cloud-0:6443";
  #   gracefulNodeShutdown = {
  #     enable = true;
  #     shutdownGracePeriod = "1m30s";
  #   };
  #   role = "agent";
  #   #tokenFile = config.sops.secrets."k3s_token".path;
  #   extraFlags = ''
  #     --node-ip 100.97.243.45
  #   '';
  # };
  # services.k3s.extraFlags = toString [
  #   "--cluster-init=false"
  #   "--docker=false"
  #   "--data-dir=/data/k3s"
  #   "--disable=traefik,servicelb,metrics-server"
  #   "--token=xxxxx"
  #   "--service-node-port-range=79-30124"
  #   "--kubelet-arg=cgroup-driver=systemd"
  #   "--kube-proxy-arg=proxy-mode=ipvs"
  #   "--kube-proxy-arg=ipvs-strict-arp=true"
  #   "--disable-cloud-controller=true"
  #   "--tls-san=aws.xxxxx.cn"
  #   "--default-local-storage-path=/data/storage"
  #   "--etcd-snapshot-schedule-cron=0 */5 * * *"
  #   "--etcd-snapshot-retention=20"
  #   "--etcd-snapshot-dir=/data/storage/etcd"
  #   "--flannel-backend=host-gw"
  # ];

  services.sftpgo.settings.httpd.bindings = [{
    address = "0.0.0.0";
    port = 8081;
  }];
  # services.static-web-server = {
  #   enable = true;
  #   listen = "[::]:9999";
  #   root = "/home/xameer/text/dist";
  #   configuration = { general = { directory-listing = true; }; };
  # };
  ## fan sound
  # ### Enable thermald for CPU thermal management
  # services.thermald.enable = true;

  # ### Enable TLP for dynamic power management
  # services.tlp = {
  #   enable = true;
  #   settings = {
  #     # Platform power profiles
  #     PLATFORM_PROFILE_ON_AC = "performance";
  #     PLATFORM_PROFILE_ON_BAT = "balanced";

  #     # CPU frequency scaling governors
  #     CPU_SCALING_GOVERNOR_ON_AC = "performance";
  #     CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

  #     # CPU energy/performance policy
  #     CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
  #     CPU_ENERGY_PERF_POLICY_ON_BAT = "power";

  #     # Turbo boost settings
  #     CPU_BOOST_ON_AC = 1;
  #     CPU_BOOST_ON_BAT = 0;

  #     # CPU performance percentage limits
  #     CPU_MAX_PERF_ON_AC = 100;
  #     CPU_MIN_PERF_ON_AC = 0;
  #     CPU_MAX_PERF_ON_BAT = 30;
  #     CPU_MIN_PERF_ON_BAT = 0;

  #     # Intel P-state driver operating mode
  #     CPU_DRIVER_OPMODE_ON_AC = "active";
  #     CPU_DRIVER_OPMODE_ON_BAT = "active";

  #     # Battery charge thresholds (prevents wear)
  #     STOP_CHARGE_THRESH_BAT1 = 80;

  #     # USB power management \u2014 disable autosuspend globally
  #     USB_AUTOSUSPEND = 0;
  #     USB_BLACKLIST_WWAN = 1;
  #     USB_EXCLUDE_BTUSB = 1;
  #     USB_EXCLUDE_PHONE = 1;
  #     USB_ALLOWLIST = "46d:c07e"; # Logitech mouse

  #     # Wi-Fi power saving
  #     WIFI_PWR_ON_AC = "off";
  #     WIFI_PWR_ON_BAT = "off";

  #     # Device state restoration
  #     RESTORE_DEVICE_STATE_ON_STARTUP = 0;
  #   };
  # };

  # ### NixOS Power Management global settings
  # powerManagement = {
  #   enable = true;
  #   cpuFreqGovernor =
  #     "schedutil"; # adaptive, best all-round for battery + performance
  #   powertop.enable = true; # helps tune extra kernel-level power settings
  # };

  ### Intel GPU tools for monitoring/diagnostics
  hardware.intel-gpu-tools.enable = true;

  # services.netdata.enable = true;
  # services.netdata.config = {
  #   global = {
  #     "page cache size" = 32; # max 32MB o memory
  #     "update every" = 30; # 30s interval
  #   };
  #   ml = {
  #     "enabled" = "yes"; # machine learning
  #   };
  # };
  # port mapping

  systemd.network.config.addRouteTablesToIPRoute2 = true;
  networking.iproute2 = {
    enable = true;
    # rttablesExtraConfig = ''
    #   1 wan_table
    #   2 vpn_table
    # '';
  };
  networking.defaultGateway = "10.168.146.157";
  # my router/mobile  doesnt allow bridge enslaving
  # networking.bridges.br0.interfaces = [ "wlp0s20f3" ];

  # networking.interfaces.br0 = {
  #   useDHCP = false; # Since you want static IP
  #   ipv4.addresses = [{
  #     address = "10.168.146.51";
  #     prefixLength = 24;
  #   }];
  # };

  services.pixiecore = {
    enable = true;
    openFirewall = true;
    dhcpNoBind = true;
    kernel = "https://boot.netboot.xyz";
  };
  services.sysprof.enable = true;
  #services.udev.packages = with pkgs; [ gnome.gnome-settings-daemon ];
  # update for blocking and filterng traffic , isolating for vm as of now.
  # cause Tailscale to rely on relay servers (DERP), which can increase latency and reduce throughput.
  # to run services on ports 80/443 and want to access them over Tailscale (or expose them via Tailscale Funnel), then I need allowedTCPPorts = [ 22 80 443 ];
  # for wired conn only
  # networking.firewall = {
  #   enable = true;
  #   allowPing = true;
  #   trustedInterfaces = [ "tailscale0" ];
  #   allowedUDPPorts = [ config.services.tailscale.port ];
  #   allowedTCPPorts = [ config.services.tailscale.port ];
  #   interfaces."tailscale0".allowedTCPPorts = config.services.openssh.ports;
  #   extraCommands = ''
  #     # Allow forwarding from VM bridge to external interface
  #     iptables -A FORWARD -i br0 -o enp0s31f6 -j ACCEPT
  #     iptables -A FORWARD -i enp0s31f6 -o br0 -m state --state RELATED,ESTABLISHED -j ACCEPT

  #     # Masquerade outbound VM traffic through host interface
  #     iptables -t nat -A POSTROUTING -s 192.168.100.0/24 -o enp0s31f6 -j MASQUERADE
  #   '';
  #   extraStopCommands = ''
  #     #vm firewall is confiured from host and runs there , it shouldnt run on host
  #     iptables -D FORWARD -i br0 -o enp0s31f6 -j ACCEPT || true
  #     iptables -D FORWARD -i enp0s31f6 -o br0 -m state --state RELATED,ESTABLISHED -j ACCEPT || true
  #     iptables -t nat -D POSTROUTING -s 192.168.100.0/24 -o enp0s31f6 -j MASQUERADE || true
  #   '';
  # };
  # for wireless interface
  networking = {
    nat = {
      enable = true;
      internalInterfaces = [ "vnet0" "vnet1" ]; # QEMU virtual NIC interfaces
      externalInterface = "wlp0s20f3"; # Host wireless interface
    };
    # interface nic nridge vnet0
    firewall = {
      enable = true;
      allowPing = true;
      trustedInterfaces = [ "tailscale0" ];
      allowedUDPPorts = [ config.services.tailscale.port 41641 ];
      allowedTCPPorts = [ config.services.tailscale.port ];

      interfaces."tailscale0".allowedTCPPorts = config.services.openssh.ports;

      extraCommands = ''
        iptables -A FORWARD -i vnet0 -o wlp0s20f3 -j ACCEPT
        iptables -A FORWARD -i wlp0s20f3 -o vnet0 -m state --state RELATED,ESTABLISHED -j ACCEPT
        iptables -t nat -A POSTROUTING -s 192.168.100.0/24 -o wlp0s20f3 -j MASQUERADE

        iptables -A FORWARD -i vnet1 -o wlp0s20f3 -j ACCEPT
        iptables -A FORWARD -i wlp0s20f3 -o vnet1 -m state --state RELATED,ESTABLISHED -j ACCEPT
        iptables -t nat -A POSTROUTING -s 192.168.101.0/24 -o wlp0s20f3 -j MASQUERADE
      '';

      extraStopCommands = ''
        iptables -D FORWARD -i vnet0 -o wlp0s20f3 -j ACCEPT || true
        iptables -D FORWARD -i wlp0s20f3 -o vnet0 -m state --state RELATED,ESTABLISHED -j ACCEPT || true
        iptables -t nat -D POSTROUTING -s 192.168.100.0/24 -o wlp0s20f3 -j MASQUERADE || true

        iptables -D FORWARD -i vnet1 -o wlp0s20f3 -j ACCEPT || true
        iptables -D FORWARD -i wlp0s20f3 -o vnet1 -m state --state RELATED,ESTABLISHED -j ACCEPT || true
        iptables -t nat -D POSTROUTING -s 192.168.101.0/24 -o wlp0s20f3 -j MASQUERADE || true
      '';
    };
  };

  # networking.firewall = {
  #   enable = true;
  #   allowPing = true;
  #   trustedInterfaces = [ "tailscale0" ];
  #   allowedUDPPorts = [ config.services.tailscale.port ];
  #   allowedTCPPorts = [ config.services.tailscale.port ];
  # };
  # networking.firewall.interfaces."tailscale0".allowedTCPPorts =
  #   config.services.openssh.ports;
  services.avahi = { enable = false; };
  services.upower = {
    enable = true;
    percentageLow = 40;
    percentageCritical = 20;
    percentageAction = 8;
    allowRiskyCriticalPowerAction = true;
    criticalPowerAction = "Hibernate";
  };

  #services.cpupower-gui.enable = true;
  #services.s6-init.enable = true;
  services.openssh = {
    enable = true;
    #allow pubkey auth and disallow pwd auth for remote login from phone, although jucicessh is enough for droid
    allowSFTP = true;
    extraConfig = ''
      Match Group sftponly
        ChrootDirectory /home/%u
        ForceCommand internal-sftp
        AllowTcpForwarding no
    '';
    # tcp keep alive is not allowed
    #virtualisation.forwardPorts = [{ from = "host"; host.port = 2222; guest.port = 22; }];
  };
  services.transmission = {
    enable = true; # Enable transmission daemon
    openRPCPort = true; # Open firewall for RPC
    settings = {
      #Override default settings
      rpc-bind-address = "0.0.0.0"; # Bind to own IP
      rpc-whitelist =
        "127.0.0.1,10.0.0.1"; # Whitelist your remote machine (10.0.0.1 in this example)
    };
  };
  services.undervolt.turbo = 1;
  #services.hoogle.enable = true;
  services.readarr.enable = true;
  # services.readarr.settings = {
  #   port = 8787;
  #   #dataDir = "/var/lib/readarr";
  #   user = "readarr";
  #   #group = "readarr";
  # };

  programs.git.enable = true;
  #services.emacs.enable = true;

  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-gnome3;
    enableSSHSupport = true;
  };
  programs.gnupg.package = pkgs.gnupg.override {
    pinentry = pkgs.pinentry-gnome3;
    guiSupport = false;
  };

  hardware.system76.power-daemon.enable = true;

  services.power-profiles-daemon.enable = false; # ppd, not default

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?

}
