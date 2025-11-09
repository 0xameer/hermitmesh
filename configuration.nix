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
    # ./sys/docker-compose.nix
    # ./sys/postgres.nix
    ./sys/networking.nix
    #./sys/syncthing-ci.nix
    ./sys/gitlab-runner.nix
    ./sys/display.nix
    inputs.nixos-hardware.nixosModules.lenovo-thinkpad-p52
    inputs.nixos-hardware.nixosModules.common-gpu-nvidia
    #inputs.windscribe-bin.nixosModules.default # Import the module
  ];

  # Bootloader
  # boot.kernelParams = [
  #   #ipv6.disable = true;
  #   #"nvidia-drm-modeset=1"
  # ];

  boot.extraModprobeConfig = ''
    options nbd max_part=16
  '';

  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = "1";
    "net.ipv6.conf.all.forwarding" = "1";
  };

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
    sandbox = true;
    system-features = lib.mkForce [
      "gccarch-x86-64-v3"
      "benchmark"
      "big-parallel"
      "kvm"
      "nixos-test"
    ];
    auto-optimise-store = true;
    trusted-users = [ "root" "xameer" ];
    cores = 10; # don't use all available CPUs
    max-jobs = 40; # number of jobs (builds) in parallel
    substituters = [
      "https://cache.nixos.org https://nixhelm.cachix.org"
      "https://cache.lix.systems"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY= nixhelm.cachix.org-1:esqauAsR4opRF0UsGrA6H3gD21OrzMnBBYvJXeddjtY="
      "cache.lix.systems:aBnZUw8zA7H35Cz2RyKFVs3H4PlGTLawyY5KRbvJR8o="
    ];
    #substituters = [ "https://nix-on-droid.cachix.org" ];
    # trusted-public-keys = [
    #   "nix-on-droid.cachix.org-1:56snoMJTXmE7wm+67YySRoTY64Zkivk9RT4QaKYgpkE=" # <---
    # ];
  };
  #networking.resolvconf.dnsExtensionMechanism = false;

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
  # enable minio and atticd and put it in a module
  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    recommendedTlsSettings = true;
    virtualHosts = {
      freshrss = {
        listen = [{
          addr = "127.0.0.1";
          port = 8087;
        }];
        serverName = "localhost";
      };
    };
  };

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
  # comes wuth the list of files in agenixSecrets modules.
  #age.secrets.tailscale-key.file = ./secrets/tailscale-key.age;
  services.tailscale = {
    enable = true;
    #authKeyFile = config.age.secrets.tailscale-key.path;
    authKeyFile = tailscale-key:$ {
      config.age.secrets."tailscale-key".path}";
    extraDaemonFlags = [ "--no-logs-no-support" ];
    useRoutingFeatures =
      "both"; # this could be: "none", "client", "server", "both".
  };

  systemd.services.tailscale-autoconnect = {
    after = [ "network-pre.target" "tailscale.service" ];
    wants = [ "network-pre.target" "tailscale.service" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig.Type = "oneshot";
    script = with pkgs; ''
      # wait for tailscaled to settle
      sleep 2

      # check if we are already authenticated to tailscale
      status="$(${tailscale}/bin/tailscale status -json | ${jq}/bin/jq -r .BackendState)"
      if [ $status = "Running" ]; then # if so, then do nothing
        exit 0
      fi

      # otherwise authenticate with tailscale
      export tailscaleAuth=$(cat /run/agenix/tailscale-key)
      ${pkgs.tailscale}/bin/tailscale up -authkey ${tailscaleAuth}
    '';
  };

  # Set Tailscale UDP as they do not stick and I have not figured out how to make ethtool settings stick.
  services.tailscale.interfaceName =
    "tailscale0"; # Tailscale Exit Nodes expect a powerful modern CPU, this could hammer your CPU with enough traffic!
  # services.networkd-dispatcher = {
  #   enable = true;
  #   rules."50-tailscale" = {
  #     onState = [ "routable" ];
  #     script = ''
  #       "${pkgs.ethtool} NETDEV = $(ip - o route get 8.8 .8 .8 | cut - f 5 - d " ") | - K enp5s0 rx-udp-gro-forwarding on rx-gro-list off
        #     '';
        #   };
        # };

        # Enable th  GNOME Desktop Environment

        # services = {
        #   xserver = {
        #    # enable = true;
        #     layout = "us";
        #     xkbVariant = "";
        #   };
        # };

        # askpass and zsh
        hardware.pulseaudio.enable = false;
      security.rtkit.enable = true;
      # services.pipewire = {
      #   enable = true;
      #   alsa.enable = true;
      #   alsa.support32Bit = true;
      #   pulse.enable = true;
      # };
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

      #  nixpkgs.hostPlatform.gcc.arch = "x86-64-v3";
      # nix.buildMachines = [{
      #   hostName = "localhost";
      #   systems = [ "x86_64-linux" ];
      #   supportedFeatures =
      #     [ "gccarch-x86-64-v3" "benchmark" "big-parallel" "kvm" "nixos-test" ];
      #   maxJobs = 20;
      # }];
      nix.distributedBuilds = true;
      # Allow unfree packages
      nixpkgs.config = {
        allowUnfree = true;
        #cudaSupport = true;
        #nvidia.acceptLicense = true;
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
      #environment.sessionVariables = { };

      environment.systemPackages = with pkgs;
        [
          (aspellWithDicts (ps: with ps; [ cs en ]))
          (python3.withPackages
            (ps: with ps; [ jedi-language-server epc python-lsp-server pybindgen ]))
          unstable.enchant
          nixfmt
          attic-client
          util-linux
          ncurses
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
          #sysprof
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
          #powertop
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
      documentation.nixos.enable = false;
      programs.screen.enable = true;
      programs.localsend.enable = true;
      programs.localsend.openFirewall = true;
      #programs.extra-container.enable = true;

      programs.nbd.enable = true;
      # for network export of disk with peers
      # services.nbd.server = {
      #   enable = (lib.length (lib.attrNames config.services.nbd.server.exports))
      #     > 0;
      #   listenAddress = "0.0.0.0";
      #   # exports zvol
      # };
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

      services.sftpgo.settings.httpd.bindings = [{
        address = "0.0.0.0";
        port = 8081;
      }];

      # ### don't Enable TLP for dynamic power management, just clean the gens

      ### Intel GPU tools for monitoring/diagnostics

      # port mapping

      # dymanic let nm handle it.
      #networking.defaultGateway = "10.168.146.157";
      # my router/mobile  doesnt allow bridge enslaving
      # networking.bridges.br0.interfaces = [ "wlp0s20f3" ];

      services.pixiecore = {
        enable = true;
        openFirewall = true;
        dhcpNoBind = true;
        kernel = "https://boot.netboot.xyz";
      };
      services.sysprof.enable = true;
      # for wireless interface

      services.avahi = { enable = false; };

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
      };
      # services.transmission = {
      #   enable = true; # Enable transmission daemon
      #   openRPCPort = true; # Open firewall for RPC
      #   settings = {
      #     #Override default settings
      #     rpc-bind-address = "0.0.0.0"; # Bind to own IP
      #     rpc-whitelist =
      #       "127.0.0.1,10.0.0.1"; # Whitelist your remote machine (10.0.0.1 in this example)
      #   };
      # };
      services.undervolt.turbo = 1;
      #services.hoogle.enable = true;
      services.readarr.enable = false;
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
