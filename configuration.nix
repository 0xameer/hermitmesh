{ inputs, sops, unstable, lib, config, pkgs, callPackage, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    # replace with inputs
    (inputs.nixopts-search + "/nix/module.nix")
    ./hardware-configuration.nix
    ./sys/docker-compose.nix
    ./sys/postgres.nix
    ./sys/syncthing-ci.nix
    inputs.nixos-hardware.nixosModules.lenovo-thinkpad-p52
    inputs.nixos-hardware.nixosModules.common-gpu-nvidia
    inputs.windscribe-bin.nixosModules.default # Import the module
  ];

  # Bootloader
  boot.kernelParams = [
    #ipv6.disable = true;
    #nvidia-drm-moeset = 1;
    #nvdidia-drm.fbdev = 1;
    #nouveau.modset = 0;
  ];
  #boot.loader.systemd-boot.netbootxyz.enable = true;
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = "1";
    "net.ipv6.conf.all.forwarding" = "1";
  };
  boot.blacklistedKernelModules =
    [ "noveau" "nvidiafb" "nvidia-drm" "nvidia-uvm" "nvidia-modset" ];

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
    substituters = [
      "https://cache.nixos.org https://nixhelm.cachix.org"
      "https://watersucks.cachix.org"
    ];
    trusted-public-keys = [
      "watersucks.cachix.org-1:6gadPC5R8iLWQ3EUtfu3GFrVY7X6I4Fwz/ihW25Jbv8="
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY= nixhelm.cachix.org-1:esqauAsR4opRF0UsGrA6H3gD21OrzMnBBYvJXeddjtY="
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
    enable = true;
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
  # services.xserver.enable = true;
  services.windscribe.enable = true;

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

  #services.tailscale.enable = true;
  #Add Tailscale to your active programs.
  #  UDP-GRO-Forwarding
  services.tailscale = {
    enable = true;

    #authKeyFile = "/run/secrets/tailscale_key";
    extraDaemonFlags = [ "--no-logs-no-support" ];
    useRoutingFeatures =
      "both"; # this could be: "none", "client", "server", "both".
  };
  # Set Tailscale UDP as they do not stick and I have not figured out how to make ethtool settings stick.
  services.tailscale.interfaceName =
    "userspace-networking"; # Tailscale Exit Nodes expect a powerful modern CPU, this could hammer your CPU with enough traffic!
  # services.networkd-dispatcher = {
  #   enable = true;
  #   rules."50-tailscale" = {
  #     onState = [ "routable" ];
  #     script = ''
  #       "${pkgs.ethtool} NETDEV=$(ip -o route get 8.8.8.8 | cut -f 5 -d " ") | -K enp5s0 rx-udp-gro-forwarding on rx-gro-list off
  #     '';
  #   };
  # };

  # Enable the GNOME Desktop Environment
  programs.xwayland.enable = true; # xWayland support for x11 apps.
  services.xserver.displayManager.gdm.enable = true;
  services.xserver.desktopManager.gnome.enable = true;

  # askpass and zsh

  services.xserver = {
    layout = "us,hi";
    xkbVariant = "";
    videoDrivers = [ "nvidia" ];
  };
  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    open = false;
    #nvdiaSettings = true;
    modesetting.enable = lib.mkDefault true;
    # powerManagement = {
    #   enable = true;
    #   finegrained = false;
    # };
  };
  hardware.opengl = {
    enable = true;
    #driSupport = true;
    extraPackages = with pkgs; [ libvdpau-va-gl ];
  };
  hardware.graphics.extraPackages = with pkgs;
    [
      intel-media-driver
      # NVIDIA is enabled by the NixOS NVIDIA hardware module.
    ];

  hardware.nvidia.prime = {
    sync.enable = true;
    offload = {
      enable = false;
      #enableOffloadCmed = false;
    };
    intelBusId = "PCI:0:2:0";
    nvidiaBusId = "PCI:1:0:0";
  };
  hardware.graphics.enable = true;
  hardware.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  users.groups.docker.members = [ "xameer" ];
  users.groups.podman = {
    gid = 10;
    members = [ "xameer" ];
  };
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
  users.defaultUserShell = pkgs.zsh;
  users.users.nginx.extraGroups = [ "acme" ];
  users.users.xameer = {
    isNormalUser = true;
    shell = pkgs.zsh;
    description = "xameer";
    extraGroups =
      [ "networkmanager" "wheel" "video" "docker" "podman" "windscribe" ];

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
  #   environment.variables = {
  #   GTK_IM_MODULE = "ibus";
  # test
  #   QT_IM_MODULE = "ibus";
  #   XMODIFIERS = "@im=ibus";
  #   LANG = "en_US.UTF-8";
  #   LC_ALL = "en_US.UTF-8";
  # };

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
  # environment.sessionVariables = {
  #   WLR_NO_HARDWARE_CURSORS = 1;
  #   XCURSOR_THEME = "default";
  # };

  environment.systemPackages = with pkgs;
    [
      (aspellWithDicts (ps: with ps; [ cs en ]))
      unstable.enchant
      nixfmt
      gnomeExtensions.appindicator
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
      tlp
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
  programs.extra-container.enable = true;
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

  environment.etc."containers/registries.conf".text = lib.mkDefault ''
    [registries.search]
    registries = ['docker.io']
  '';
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
  # port binding
  # (elemAt config.services.sftpgo.settings.httpd.bindings 0).port
  #  services.openbao = {
  #   enable = true;
  #   settings = {
  #     ui = true;
  #     plugin_directory = "/run/openbao/plugins";
  #     listener.default = {
  #       type = "tcp";
  #       tls_acme_email = config.security.acme.defaults.email;
  #       tls_acme_domains = [ "example.com" ];
  #       tls_acme_disable_http_challenge = true;
  #     };
  #     cluster_addr = "http://127.0.0.1:8201";
  #     api_addr = "https://example.com";
  #     storage.raft.path = "/var/lib/openbao";
  #   };
  # };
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
  services.netdata.enable = true;
  services.netdata.config = {
    global = {
      "page cache size" = 32; # max 32MB o memory
      "update every" = 30; # 30s interval
    };
    ml = {
      "enabled" = "yes"; # machine learning
    };
  };
  # port mapping
  systemd.network.config.addRouteTablesToIPRoute2 = true;
  networking.iproute2 = {
    enable = true;
    # rttablesExtraConfig = ''
    #   1 wan_table
    #   2 vpn_table
    # '';
  };
  services.pixiecore = {
    enable = true;
    openFirewall = true;
    dhcpNoBind = true;
    kernel = "https://boot.netboot.xyz";
  };
  services.sysprof.enable = true;
  #services.udev.packages = with pkgs; [ gnome.gnome-settings-daemon ];
  networking.firewall = {
    enable = true;
    trustedInterfaces = [ "tailscale0" ];
    allowedUDPPorts = [ config.services.tailscale.port ];
    allowedTCPPorts = [ config.services.tailscale.port ];
  };
  networking.firewall.interfaces."tailscale0".allowedTCPPorts =
    config.services.openssh.ports;
  services.avahi = { enable = false; };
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

  # systemd.services.tailscale-autoconnect = {

  #   description = "Automatic connection to Tailscale";

  #   # make sure tailscale is running before trying to connect to tailscale

  #   after = [ "network-pre.target" "tailscale.service" ];

  #   wants = [ "network-pre.target" "tailscale.service" ];

  #   wantedBy = [ "multi-user.target" ];

  #   # set this service as a oneshot job

  #   serviceConfig.Type = "oneshot";

  #   # have the job run this shell script

  #   script = with pkgs; ''

  #     # wait for tailscaled to settle

  #     sleep 2

  #     # check if we are already authenticated to tailscale

  #     status="$(${tailscale}/bin/tailscale status -json | ${jq}/bin/jq -r .BackendState)"

  #     if [ $status = "Running" ]; then # if so, then do nothing

  #     exit 0

  #     fi

  #     # otherwise authenticate with tailscale

  #     ${tailscale}/bin/tailscale up -authkey tskey-examplekeyhere # get this from admin console

  #   '';
  # };
  #   services.tt-rss = {
  #   enable = true;
  #   database = {
  #     type = "pgsql";
  #   };
  #   selfUrlPath = "http://<Host>";
  #   virtualHost = "<Host>";
  #   pluginPackages = [ (pkgs.callPackage ./freshapi.nix {}) ];
  # };
  # virtualHosts."<HOST from above>" = {
  #     locations."~ /plugins\\.local/.*/api/.*\\.php(/|$)" = {
  #       extraConfig = ''
  #         fastcgi_split_path_info ^(.+\.php)(/.+)$;
  #         try_files $fastcgi_script_name =404;
  #         set $path_info $fastcgi_path_info;
  #         fastcgi_param PATH_INFO $path_info;
  #         fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
  #         fastcgi_pass unix:/run/phpfpm/tt-rss.sock;
  #         include ${config.services.nginx.package}/conf/fastcgi_params;
  #         fastcgi_index index.php;
  #       '';
  #     };
  # };
  # networking.firewall.extraCommands = "iptables -t nat -A POSTROUTING -d <destination_ip> -p tcp -m tcp --dport <destination_port> -j MASQUERADE";
  # networking = {
  #   firewall.extraCommands =
  #     "iptables -t nat -A POSTROUTING -d 192.168.171.5 -p udp -m udp --dport 1194 -j MASQUERADE";
  #   nat.forwardPorts = [{
  #     proto = "udp";
  #     sourcePort = 11194;
  #     destination = "192.168.171.5:1194";
  #   }];
  # };
  #   networking.nat = {
  #   enable = true;
  #   internalIPs = [ "192.168.2.0/24" "192.168.3.0/24" "192.168.4.0/24" ];
  #   internalInterfaces = [ "enp2s0" "enp3s0" "enp4s0" ];
  #   externalInterface = "eth0";
  #   forwardPorts = [
  #     { destination = "127.0.0.1"; sourcePort = 5001;}
  #   ];
  # };
  # services.autossh.sessions = [{
  #   extraArguments = "-N -D8080 socksuser@123.123.123.123";
  #   name = "sshproxy";
  #   user = "socksuser";
  # }];

  programs.git.enable = true;
  services.emacs.enable = true;

  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-gnome3;
    enableSSHSupport = true;
  };
  programs.gnupg.package = pkgs.gnupg.override {
    pinentry = pkgs.pinentry-gnome3;
    guiSupport = false;
  };
  ### fix me
  #services.thermald.enable = true;
  # services.tlp = {
  #   settings = {
  #     CPU_BOOST_ON_AC = 1;
  #     CPU_BOOST_ON_BAT = 0;
  #     CPU_SCALING_GOVERNOR_ON_AC = "performance";
  #     CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
  #   };
  # };
  # services.tlp = {
  #   #enable = true;
  #   settings = {
  #     PLATFORM_PROFILE_ON_AC = "performance";
  #     PLATFORM_PROFILE_ON_BAT = "balanced";
  #     CPU_SCALING_GOVERNOR_ON_AC = "performance";
  #     CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
  #     CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
  #     CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
  #     CPU_BOOST_ON_AC = 1;
  #     CPU_BOOST_ON_BAT = 0;
  #     CPU_MAX_PERF_ON_AC = 100;
  #     CPU_MIN_PERF_ON_AC = 0;
  #     CPU_MAX_PERF_ON_BAT = 30;
  #     CPU_MIN_PERF_ON_BAT = 0;
  #     CPU_DRIVER_OPMODE_ON_AC = "active";
  #     CPU_DRIVER_OPMODE_ON_BAT = "active";
  #     STOP_CHARGE_THRESH_BAT1 = 80;
  #     USB_AUTOSUSPEND = 0;
  #     USB_BLACKLIST_WWAN = 1;
  #     WIFI_PWR_ON_AC = "off";
  #     WIFI_PWR_ON_BAT = "off";
  #     RESTORE_DEVICE_STATE_ON_STARTUP = 0;
  #     USB_ALLOWLIST = "46d:c07e"; # Logitech mouse
  #     USB_EXCLUDE_BTUSB = 1;
  #     USB_EXCLUDE_PHONE = 1;
  #     #RUNTIME_PM_BLACKLIST = "46d:c07e";
  #   };

  # extraConfig = ''
  #   USB_AUTOSUSPEND=0
  # '';
  #  };

  # system.activationScripts.cpu-frequency-set =
  #   let max-freq = 75; # 100 = the maximum capacity of my CPU
  #   in lib.mkIf (max-freq != null) {
  #     text = ''
  #       max_perf_pct=/sys/devices/system/cpu/intel_pstate/max_perf_pct
  #       value=${toString max-freq}
  #       if [[ -f $max_perf_pct ]]; then
  #         echo $value > $max_perf_pct
  #       fi
  #     '';
  #     deps = [ ];
  #   };

  #powerManagement.cpuFreqGovernor = "schedutil";
  ### Intel
  hardware.intel-gpu-tools.enable = true;

  ### NixOS power management
  # powerManagement = {
  #   enable = true;
  #   #cpufreq.min = 800000;
  #   #cpufreq.max = 2200000;
  #   powertop.enable = true;
  #   #powerUpCommands =
  #   cpuFreqGovernor = "schedutil"; # power, performance, ondemand
  # };

  hardware.system76.power-daemon.enable = true;

  services.power-profiles-daemon.enable = true; # ppd, not default
  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?

}
