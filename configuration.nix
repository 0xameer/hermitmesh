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
    inputs.windscribe-bin.nixosModules.default # Import the module
  ];

  # Bootloader
  #boot.kernelParams = { ipv6.disable = true; };
  #boot.loader.systemd-boot.netbootxyz.enable = true;
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = "1";
    "net.ipv6.conf.all.forwarding" = "1";
  };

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
  #networking.resolvconf.dnsExtensionMechanism = false;
  networking.hostName = "thinkpad"; # Define your hostname.
  networking.wireless = { enable = false; };

  networking.networkmanager.enable = true;
  #  services.wg-netmanager.enable = true;
  #networking.nameservers = [ "8.8.8.8" "9.9.9.9" ];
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
  # services.xserver.enable = true;
  services.windscribe.enable = true;
  # services.freshrss = {
  #   enable = true;
  #   virtualHost = "localhost";
  #   defaultUser = "xam";
  #   passwordFile = "/run/secrets/freshrss";
  #   dataDir = "/var/lib/freshrss";
  #   baseUrl = "https://freshrss.localhost";
  #   database = { type = "sqlite"; };
  # };
  # services.freshrss = {
  #   enable = true;
  #   baseUrl = "http://localhost.fresh";
  #   authType = "none";
  # };
  systemd.services.duckdns = {
    description = "DuckDNS update service";
    after = [ "network-online.target" "multi-user.target" ];
    serviceConfig = { ExecStart = "/home/xameer/clone/update-duck.sh"; };
  };

  systemd.timers.duckdns = {
    description = "Run DuckDNS update script periodically";
    timerConfig = {
      OnBootSec = "5m"; # Start 5 minutes after boot
      OnUnitActiveSec = "1m"; # Run every hour
    };
    wantedBy = [ "timers.target" ];
  };
  security.acme = {
    acceptTerms = true;
    defaults.email = "jasitis@gmail.com";
    certs."xameer.duckdns.org" = {
      dnsProvider = "duckdns";
      environmentFile = "/home/xameer/clone/duckdns_token";
      group = "nginx";
    };
  };
  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    recommendedTlsSettings = true;
    virtualHosts = {
      "xameer.duckdns.org" = {
        useACMEHost = "xameer.duckdns.org";
        forceSSL = true;
        locations."/" = { proxyPass = "http://127.0.0.1:8081"; };
      };
      ${config.services.nixopts-search.host} = {
        enableACME = true;
        #forceSSL = true;
        addSSL = true;
        # mut exclus to enableacme
        #useACMEHost = "localhost";
        serverAliases = [ "*.localhost" ];
        acmeRoot = "/var/lib/acme/localhost";
        locations."/" = { root = "/var/www/localhost/opts"; };

        listen = [
          # ipv4 loopback
          {
            addr = "localhost";
            port = 8089;
          }
          # ipv6 loopback
          {
            addr = "::0";
            port = 8089;
          }
        ];
      };
    };
  };

  services.nixopts-search = {
    enable = true;
    compression = {
      brotli.enable = true;
      gzip.enable = true;
    };
    host = "localhost";

    modules.nixos = {
      title = "NixOS 25.05";

      paths = import (pkgs.path + "/nixos/modules/module-list.nix");

      origins = [{
        base = pkgs.path + "/nixos/modules";
        url = "https://github.com/NixOS/nixpkgs/tree/nixos-25.05/nixos/modules";
      }];

      specialArgs = {
        inherit pkgs lib;
        modulesPath = pkgs.path + "/nixos/modules/";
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
    layout = "us";
    xkbVariant = "";
    videoDrivers = [ "nvidia" ];
  };
  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.beta;
    open = true;
    modesetting.enable = true;
    powerManagement = {
      enable = true;
      finegrained = false;
    };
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

  # hardware.nvidia.prime = {
  #   sync.enable = true;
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
    cudaSupport = true;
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
    dict-dir ${pkgs.aspellWithDicts (ps: with ps; [ en ])}/lib/aspell
  '';
  environment.extraInit = ''
    export PATH="$HOME/.local/bin:$PATH"
  '';
  environment.localBinInPath = true;

  environment.systemPackages = with pkgs;
    [
      (aspellWithDicts (ps: with ps; [ cs en ]))
      unstable.enchant
      nixfmt
      sysprof
      joplin-desktop
      multimarkdown
      nix-index
      osquery
      vllm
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
      #(pkgs.callPackage ./pkgs/cli-ext.nix { })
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
  programs.nix-ld.package = nix-ld-rs;
  programs.nix-ld.libraries = with pkgs;
    [

      # Add any missing dynamic libraries for unpackaged programs

      # here, NOT in environment.systemPackages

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
