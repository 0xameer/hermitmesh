{
  description = "NixOS configuration";
  nixConfig = {
    extra-trusted-public-keys =
      "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=";
    extra-substituters = "https://devenv.cachix.org";
  };

  outputs =
    inputs@{ self
    , nixpkgs
    , sops-nix
    , agenix
    , nixos-hardware
    , opsops
    , arion
    , mvn2nix
    , lix-module
    , nvf
    , disko
    , lix
    , rust-overlay
    , hercules-ci-agent
    , impermanence
    , nix2container
    , ddnPkg
    , home-manager
    , nur
    , fenix
    , nix-on-droid
    , emacs-overlay
    , pre-commit-hooks
    , nixgl
    , rycee-nurpkgs
    , nixpkgs-unstable
    , devshell
    , devenv
    , ...
    }:
    let
      system = "x86_64-linux";
      inherit (nixpkgs.lib) genAttrs replaceStrings;
      inherit (nixpkgs.lib.filesystem)
        packagesFromDirectoryRecursive listFilesRecursive;

      forAllSystems = nixpkgs.lib.genAttrs nixpkgs.lib.platforms.unix;
      configArgs = {
        inherit inputs;
        nix-config = self;
        pkgs-stable = inputs.nixpkgs-stable.legacyPackages.${system};
      };
      # Nix function which takes a userHome optional argument, which has a default,
      #and files, which is an object where we link our file references in secrets.nix
      #to actual encrypted files created by the agenix -e command.
      agenixSecrets = { userHome ? "/home/xameer", files, }: {
        age = {
          identityPaths = [
            "/etc/ssh/ssh_host_ed25519_key"
            "/etc/ssh/ssh_host_rsa_key"
            "${userHome}/.ssh/id_rsa"
          ];

          secrets = files;
        };
      };
      # nameOf = path:
      #   replaceStrings [ ".nix" ] [ "" ] (baseNameOf (toString path));
      unstable = import nixpkgs-unstable {
        inherit system;
        config.allowBroken = true;

      };
      overlays = [
        #Not a priroty at this stage
        #(import ./postgrest.nix)
        #(prev: final: { local = import ./pkgs { inherit pkgs; }; })
        devenv.overlays.default
        lix-module.overlays.default
        # a maven package overlay
        # mvn2nix.overlay
        lix-module.overlays.lixFromNixpkgs
        # (import ./overlay.nix)
        emacs-overlay.overlays.default
        (final: prev: { inherit (nur.repos) instantos; })
        nur.overlays.default
        nixgl.overlay
        rust-overlay.overlays.default
      ];
      # to reuse for non phone hosts and vms
      sharedModules = [
        nixos-hardware.nixosModules.lenovo-thinkpad-p52
        sops-nix.nixosModules.sops
        lix-module.nixosModules.default
        disko.nixosModules.disko
        agenix.nixosModules.default
        #lix-module.overlays.lixFromNixpkgs
        ./configuration.nix
        (import ./overlays)
        (agenixSecrets {
          files = {
            # do this for k3s for starters
            "tailscale-key".file = ./secrets/tailscale-key.age;
            "thinkpadTest-vm".file = ./secrets/thinkpadTest-vm-64.age;
            "authentication-token".file =
              ./secrets/gitlab-runner/authentication-token.age;
            "shell-token".file = ./secrets/gitlab-runner/shell-token.age;
            "kubernetes-token".file =
              ./secrets/gitlab-runner/kubernetes-token.age;
            # todo docker token
          };
        })

        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;

          home-manager.sharedModules = [
            agenix.homeManagerModules.default
            sops-nix.homeManagerModules.sops
            nvf.homeManagerModules.default
          ];
          home-manager.extraSpecialArgs = {
            flake-inputs = inputs // { inherit nixpkgsFor; };
            inherit inputs rycee-nurpkgs system unstable nixgl agenix nvf;
          };
          home-manager.backupFileExtension = "hm-backup";

          home-manager.users.xameer = import ./home.nix;
        }
      ];
      ddn = ddnPkg.packages.${system}.default;
      nixpkgs_2305 = import
        (fetchTarball
          "https://github.com/NixOS/nixpkgs/archive/refs/tags/23.05.tar.gz")
        { };
      nixpkgsFor = forAllSystems (system:
        import nixpkgs {
          inherit system;
          overlays = overlays;
          config.allowBroken = true;

        });
      inherit (self) outputs;
      inherit (inputs.nixpkgs.lib) nixosSystem;
      pkgs = import nixpkgs {
        inherit system;
        config.nvidia.acceptLicense = true;
        config.allowUnfree = true;
        config.allowBroken = true;
        permittedInsecurePackages = [ "python3.12-apache-airflow-2.7.3" ];
      };

      deployment = pkgs.effects.runArion {
        name = "netdata";
        modules = ./netdata-arion-compose.nix;
        directory = ./data;
        secretsMap.docker = "default-docker";
        userSetupScript = ''
                 # Uses secretsMap.docker value
          writeDockerKey
          useDockerHost 203.0.113.2 12376
        '';
      };
      nix2containerPkgs = nix2container.packages.x86_64-linux;
      ubuntu = nix2containerPkgs.nix2container.pullImage {
        imageName = "ubuntu";
        imageDigest =
          "sha256:83f0c2a8d6f266d687d55b5cb1cb2201148eb7ac449e4202d9646b9083f1cee0";
        sha256 = "sha256-REVWq8ROIm3GrRWXcNJqFkCLVKbVXKxuTAMgn7bqscQ=";
        arch = "x86_64";
      };

    in
    {
      # a lot of inline code , need be modularised later
      # \u276f nix run -L .\#checks.x86_64-linux.test.driverInteractive
      # later
      # nixosModules.site = { config, lib, ... }: {
      #   options = {
      #     blog.services.blogsite.enable =
      #       lib.mkEnableOption "enable blog's site";
      #     blog.services.blogsite.domain = lib.mkOption {
      #       type = lib.types.str;
      #       default = "devblog.com";
      #     };
      #     blog.services.blogsite.port = lib.mkOption {
      #       type = lib.types.port;
      #       default = 3000;
      #     };
      #   };
      # };

      checks.${system}.test = pkgs.testers.runNixOSTest {
        name = "test";
        nodes.machine1 = _: # { config, pkgs, ... }:
          {
            services.getty.autologinUser = "root";
            imports = [ inputs.impermanence.nixosModules.impermanence ];
          };
        # If developing a proper test script, see
        # https://nixos.org/manual/nixos/stable/#ssec-machine-objects
        testScript = "start_all()";
      };

      nixosModules.base = { pkgs, lib, ... }: {
        system.stateVersion = "25.05";

        # Configure networking
        networking.useDHCP = false;
        networking.interfaces.eth0.useDHCP = true;

        # Create user "test"
        services.getty.autologinUser = "test";
        users.users.test.isNormalUser = true;

        # Enable passwordless \u2018sudo\u2019 for the "test" user
        users.users.test.extraGroups = [ "wheel" ];
        security.sudo.wheelNeedsPassword = false;
      };
      #kubectl api-resources , kind data objects from yml files
      nixosModules.vm = { inputs, unstable, config, ... }:
        let

          nginxImage = pkgs.dockerTools.pullImage {
            imageName = "nginx";
            imageDigest =
              "sha256:4ff102c5d78d254a6f0da062b3cf39eaf07f01eec0927fd21e219d0af8bc0591";
            hash = "sha256-Fh9hWQWgY4g+Cu/0iER4cXAMvCc0JNiDwGCPa+V/FvA=";
            finalImageTag = "1.27.4-alpine";
          };
        in
        {

          # # Make VM output to the terminal instead of a separate window
          # virtualisation.vmVariant.virtualisation.graphics = false;
          # todo add secrets
          system.stateVersion = "25.05";
          imports = [
            ./sys/runner.nix
            ./sys/monitor.nix
            #./zecrets.nix
            inputs.sops-nix.nixosModules.sops
          ];
          # fix gitlab runner name has to be same as specified in secrets.yaml
          # registrationConfigFile =
          #   config.sops.secrets.gitlab-runner-reg-config.path;

          services.gitlab-runner2.enable = true;
          services.gitlab-runner2.registrationConfigFile =
            /etc/gitlab-runner/config.toml;
          systemd.services.gitlab-runner.path = [ "/run/wrappers" ];
          sops.secrets.k3s_token = { sopsFile = ./secrets.yaml; };

          services.k3s = {
            enable = true;
            # todo
            # deploy charts
            # deploying pods
            autoDeployCharts.hello-world = {
              name = "hello-world";
              repo = "https://helm.github.io/examples";
              version = "0.1.0";
              hash = "sha256-U2XjNEWE82/Q3KbBvZLckXbtjsXugUbK6KdqT5kCccM=";
              # configure the chart values like you would do in values.yaml
              values = {
                replicaCount = 3;
                serviceAccount.create = false;
                servcie.port = 8080;
              };
            };

            manifests.nginx.content = {
              apiVersion = "v1";
              kind = "Pod";
              metadata = {
                name = "nginx";
                labels."app.kubernetes.io/name" = "proxy";
              };
              spec.containers = [
                {
                  name = "nginx";
                  # or
                  #          image = "${nginxImage.imageName}:${nginxImage.imageTag}";
                  image = "nginx:1.14.2";
                  ports = [{
                    containerPort = 80;

                    name = "http-web-svc";
                  }];
                }
                {
                  apiVersion = "v1";
                  kind = "Service";
                  metadata.name = "nginx-service";
                  spec = {
                    selector."app.kubernetes.io/name" = "proxy";

                    ports = [{
                      name = "pod";
                      protocol = "TCP";
                      port = 80;
                      targetPort = "http-web-svc";
                    }];
                  };
                }
              ];
            };
            #age.secrets.tailscale-key.file = ../secrets/tailscale-key.age;
            tokenFile = config.sops.secrets.k3s_token.path;
            serverAddr = "https://srv-cloud-0:6443";
            gracefulNodeShutdown = {
              enable = true;
              shutdownGracePeriod = "1m30s";
            };

            #tokenFile = config.sops.secrets."k3s_token".path;
            role = "server";
            # No need to download/run extra pods
            extraFlags = [
              "--disable-cloud-controller"
              "--disable-network-policy"
              "--disable=metrics-server"
              "--disable=traefik"
              "--disable=servicelb"
              "--disable=local-storage"
            ];
          };

          # #k3d cluster create \
          # --k3s-server-arg "--kube-proxy-arg=conntrack-max-per-core=0" \
          # --k3s-agent-arg "--kube-proxy-arg=conntrack-max-per-core=0"
          environment.systemPackages = with pkgs; [
            pulumi
            pass
            oath-toolkit
            (builtins.getFlake
              "github:budimanjojo/talhelper").packages.x86_64-linux.default
            # talosctl
            # talhelperPkg
            kubectl
            kube3d
            # kubernetes-helm
            clusterctl
            # cilium-cli
            # bws
          ];
          services.pcscd.enable = true;
          programs.zsh.enable = true;
          programs.gnupg.agent = {
            enable = true;
            #pinentryFlavor = "curses";
            pinentryPackage = pkgs.pinentry-curses;
            enableSSHSupport = true;
          };
          programs.gnupg.package = pkgs.gnupg.override {
            pinentry = pkgs.pinentry-curses;
            guiSupport = false;
          };
          programs.git.enable = true;

          virtualisation.vmVariant = {
            # why

            # ssh using empty password as root
            services.openssh = {
              enable = true;
              settings = {
                PermitRootLogin = "yes";
                PasswordAuthentication = true;
                PermitEmptyPasswords = "yes";
                UsePAM = false;
              };
            };

            users.users.root.hashedPassword = "";

            virtualisation = { lib, ... }: {
              #due to  disko
              diskimage = null;
              useDefaultFilesystems = false;
              # diisables the default /, /boot, swap layout
              #that qemu-vm.nix would otherwise provide.
              # diskimage =null; prevents NixOS from creating
              #its own default qcow2 \u2014 instead, Disko generates
              #it dynamically in $tmp.
              # end of disko props
              diskSize = 40960;
              #         System mounts from Disko

              # ram
              memorySize = 8192;
              cores = 5;
              graphics = false;
              #useNixStoreImage = true;
              # build is slow for ipxe boot
              qemu.diskInterface = "virtio";
              directBoot.enable = true;
              useBootLoader = false;
            };
          };

        };

      nixosConfigurations = {
        linuxVM = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit unstable inputs sops-nix nix2container; };
          modules = [
            self.nixosModules.base
            self.nixosModules.vm
            sops-nix.nixosModules.sops
          ];
        };

        # one for container
        # nix build .#nixosConfigurations.machineIso.config.system.build.isoImage
        # toplevel=$(nixos-rebuild build --no-flake)
        # nixos-anywhere --store-paths "$diskoScript" "$toplevel" root@target-host

        machineIso = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./configuration.nix
            # optional get system hm module here.
            (nixpkgs
              + "/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix")
            (nixpkgs + "/nixos/modules/installer/cd-dvd/channel.nix")
            ({ pkgs, lib, ... }: {
              # Enable SSH in the boot process.
              systemd.services.sshd.wantedBy =
                pkgs.lib.mkForce [ "multi-user.target" ];
              users.users.root.openssh.authorizedKeys.keys = [
                "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAKshqnmWvq+0PuQ//zV+AhYNUwu04OBfdacbAloe9GG xameer@disroot.org"
              ];
              isoImage.squashfsCompression = "gzip -Xcompression-level 1";
              networking = {
                usePredictableInterfaceNames = false;
                useDHCP = lib.mkDefault true;
                nameservers = [ "8.8.8.8" ];
              };
            })
          ];
        };
        # Phone
        droid = nix-on-droid.lib.nixOnDroidConfiguration {
          modules = [ sharedModules ] ++ [
            ./nix-on-droid.nix

            # list of extra modules for Nix-on-Droid system
            # { nix.registry.nixpkgs.flake = nixpkgs; }
            # ./path/to/module.nix

            # or import source out-of-tree modules like:
            # flake.nixOnDroidModules.module
          ];

          # list of extra special args for Nix-on-Droid modules
          extraSpecialArgs = {
            # rootPath = ./.;
          };

          # set nixpkgs instance, it is recommended to apply `nix-on-droid.overlays.default`
          pkgs = import nixpkgs {
            system = "aarch64-linux";

            overlays = [
              nix-on-droid.overlays.default
              # add other overlays
            ];
          };

          # set path to home-manager flake
          home-manager-path = home-manager.outPath;
        };
        # a container for host

        # to test the builds
        thinkpadTest-vm = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";

          specialArgs = {
            inherit inputs system nixgl unstable rycee-nurpkgs nix2container
              disko lix-module;
          };

          #add to ssh.nix
          # matchBlocks = {
          # "github.com" = {
          #     extraOptions.IdentityFile = "~/.ssh/github";
          #   };
          #   "*" = {
          #     identityFile = [ "~/.ssh/-xameer"  ];
          #     extraOptions = {
          #       IdentitiesOnly = "yes";
          #       IdentityAgent = "/run/user/${toString config.home.uid}/gnupg/S.gpg-agent.ssh";
          #     };
          #   };
          # };
          #end
          modules = sharedModules ++ [{
            disabledModules = [ ./hardware-configuration.nix ];
            virtualisation.libvirtd.enable = true;
            # 	    virtualisation.libvirtd.qemu.verbatimConfig = ''
            #   lock_manager = "lockd"
            # '';

            virtualisation.vmVariant = { lib, ... }: {
              virtualisation = {
                docker = {
                  enable = true;
                  storageDriver = "overlay2";
                };
                # .memorySize and cores define RAM and CPUs, but not disk size.
                memorySize = 8192;
                cores = 5;
                graphics = true;

                forwardPorts = [{
                  from = "guest";
                  guest.address = "10.0.2.15";
                  guest.port = 80;
                  host.address = "127.0.0.1";
                  host.port = 8080;
                }];

                resolution = {
                  x = 1280;
                  y = 1024;
                };
                # complicates locking
                # nic vent over for linux bridges for wireless
                # one netdev user / port few
                #Splitting is especially safer if you interpolate variables or paths containing spaces or commas
                #, since Nix wont try to escape or join them incorrectly.
                # from disko

                qemu.networkingOptions = [
                  # forwards connections from the vm localhost to the remote guest.connect with the host's SSH service (port 22)
                  #by accessing the localhost's port 2222
                  "-nic user,model=virtio-net-pci,hostfwd=tcp::2222-:22"
                  "-nic user,model=virtio-net-pci,hostfwd=tcp::8088-:8088"
                ];
                # 1st line
                # QEMU accesses the file at the raw block level and acts as an intermediary.
                # Inside the QEMU virtual machine, the image is exposed as a block device (for example /dev/vda), which the guest operating system can partition, format, and mount
                # host simply opens and reads/writes the image file for QEMU’s I/O. Unless you separately mount the image on the host (which you should not do concurrently), the file is NEVER mounted on the host as a filesystem.
                qemu.options = [
                  # bad line created a write lock dont ever use it, without overlay, even with ooverly
                  #shared writelock ll cause inconsistencies on concurrent write
                  # taken care of by cache
                  "-device virtio-balloon-pci,id=balloon0"
                  #"-enable-kvm"
                  "-machine type=pc,accel=kvm"
                  "-m 4096"
                  # with tcg it contradics kvm accel, which speed it up
                  # tcg- a software-based CPU emulator within QEMU, its very slow
                  "-cpu host,migratable=off"
                  "-smp cores=5,sockets=1,threads=1"
                  "-mem-prealloc"
                  "-object iothread,id=iothread0"
                  "-device virtio-gpu-pci"
                  "-device virtio-serial-pci"
                  # fix for venus
                  #"-device virtio-vgpu-gl-pci,xres=1920,yres=1080,virglrenderer=yes,venus=off"
                  "-display gtk"
                  "-vga virtio"
                  "-display gtk,zoom-to-fit=false"
                  # Enable copy/paste
                  # https://www.kraxel.org/blog/2021/05/qemu-cut-paste/
                  "-chardev qemu-vdagent,id=ch1,name=vdagent,clipboard=on"
                  "-display gtk,gl=on"
                ];
                # gets mounted on tmp, not persistent yet
                sharedDirectories = {
                  # ssh daemon fails to load , ll copy from host to vm
                  # keys = {
                  #   source = "/etc/ssh";
                  #   target = "/etc/ssh";
                  #   securityModel =
                  #     "passthrough"; # preserves ownership and permissions
                  # };
                  dconfDir = {
                    source = "/home/xameer/.config/dconf";
                    target = "/home/xameer/.config/dconf";
                    securityModel =
                      "passthrough"; # preserves ownership and permissions
                  };
                  dotDir = {
                    source = "/home/xameer/clone/dot";
                    target = "/home/xameer/clone/dot";
                    securityModel =
                      "passthrough"; # preserves ownership and permissions
                  };
                  authorizedKeys = {
                    source = "/home/xameer/.ssh";
                    target = "/home/xameer/.ssh";
                    # test
                    securityModel =
                      #   "mapped-xattr"; # safer, or use passthrough with read-only
                      # options = [ "ro" ];

                      "passthrough"; # preserves ownership and permissions
                  };
                  homeConf = {
                    source = "/home/xameer/.config";
                    target = "/home/xameer/.config";
                    securityModel =
                      "passthrough"; # preserves ownership and permissions
                  };
                  homeLocal = {
                    source = "/home/xameer/.local";
                    target = "/home/xameer/.local";
                    securityModel =
                      "passthrough"; # preserves ownership and permissions
                  };
                  emacsConfig = {
                    source = "/home/xameer/.emacs.d";
                    target = "/home/xameer/.emacs.d";
                    securityModel =
                      "passthrough"; # preserves ownership and permissions
                  };
                };
              };
              # partitions Automatically populated from Disko
              # share host's nix/store
              nix.settings = {
                substituters = [
                  " https://cache.nixos.org ssh://xameer@thinkpad-1:22"

                ];
                trusted-substituters =
                  [ "https://cache.nixos.org ssh://xameer@thinkpad-1:22" ];
              };
              # fileSystems."/boot".device =
              #   lib.mkForce "/dev/disk/by-partlabel/disk-main-ESP";
              hardware.graphics.enable = true;

              # no bios uefi Disko determines and mounts /boot
              #virtualisation.bootLoaderDevice = "/dev/vda";

              #
              boot = { lib, ... }: {
                loader.systemd-boot.enable = true;
                loader.efi.canTouchEfiVariables = true;
                loader.grub.enable = false;
                resumeDevice = lib.mkForce null;
                initrd.postDeviceCommands = ''
                  echo "Waiting for virtio disk..."
                  udevadm settle
                '';
                # early loading
                initrd.kernelModules = [
                  "acpi_cpufreq"
                  "virtio-input"
                  "virtio_pci"

                  "virtio_gpu"
                  "virtio_mmio"
                  "virtio-blk"
                  "vfio-pci"
                ];
                blacklistedKernelModules = [ "nouveau" "nvidiafb" ];
                # runtime loading
                kernelModules = [
                  "hwmon"
                  "coretemp"
                  "vhost_net"
                  "virtio_balloon"
                  "kvm"
                  "nvidia-uvm"
                  "drm"
                  "drm_virtio"
                ];
                kernelParams = [
                  "intel_iommu=on"
                  "iommu=pt"
                  "vfio-pci.ids=10de:1cbb,10de:0fb9"
                  "fsck.mode=force"
                  "fsck.repair=yes"
                ];
              };

              services.qemuGuest.enable = true;

              services.swapspace.enable = true;

              # hardware-configuraion.nix disabled froom shared modules

              # ssh using empty password as root
              services.xserver.enable = true;
              # use with modesettings as a fallback, for problems
              services.xserver.videoDrivers = [ "virtio" ];

              environment.systemPackages = with pkgs; [
                mesa
                zsh
                agenix.packages.${system}.default
                util-linux
                ncurses
                wlroots
                libGL
                cryptsetup
                bruteforce-luks
              ];
              networking = {
                interfaces.eth0.useDHCP = true; # For net0 (default)
                interfaces.eth1.useDHCP = true; # For net1

                # Optional static IP configs per your NAT subnets:
                # interfaces.eth0.ipv4.addresses = [{ address = "192.168.100.10"; prefixLength = 24; }];
                # interfaces.eth1.ipv4.addresses = [{ address = "192.168.101.10"; prefixLength = 24; }];

                # Default gateway will come via DHCP, router is host NAT IP on each subnet
                nameservers = [ "8.8.8.8" "1.1.1.1" ];
              };
              # networking.defaultGateway =
              #   "10.0.2.2"; # Default gateway for QEMU user network
              # networking.nameservers = [ "8.8.8.8" ]; # Or your preferred DNS
              # my uuid 54e35868-15c6-407a-a14d-cf7b46b8f48b
              # services.getty = {
              #   autologinUser = "root";
              #   autologinOnce = true;
              # };

              environment.loginShellInit = ''
                   if [ "$(tty)" = /dev/tty1 ]; then
                #     # set runtime TEST RUNTIME DIR
                #     export XDG_RUNTIME_DIR="/run/user/$UID"
                #     # For software rendering fallback in VM
                     export WLR_RENDERER=pixman
                #     # Optionally override Mesa driver to swrast for software rendering
                     export MESA_LOADER_DRIVER_OVERRIDE=swrast
                #     # Remove indirect GL unless strictly needed
                      export LIBGL_ALWAYS_INDIRECT=1

                #       #exec dbus-run-session -- gnome-session
                   fi
              '';

              environment = {
                sessionVariables = {
                  WLR_NO_HARDWARE_CURSORS = "1";
                  XDG_SESSION_TYPE = "wayland";
                  WAYLAND_DISPLAY = "wayland-0";
                  # permitting wlroots to fallback to
                  #oftware rendering when hardware acceleration is unavailable.
                  WLR_RENDERER_ALLOW_SOFTWARE = "1";

                  # Custom variable if used in script
                  __NV_PRIME_RENDER_OFFLOAD = "1";
                  # __NV_PRIME_RENDER_OFFLOAD_PROVIDER = "NVIDIA-G0";
                  __GLX_VENDOR_LIBRARY_NAME = "mesa";
                  LIBVA_DRIVER_NAME = "iHD";
                  VDPAU_DRIVER =
                    "va_gl"; # bridges VDPAU → VAAPI if any app expects VDPAU
                  #__VK_LAYER_NV_optimus = "NVIDIA_only";
                };
                variables = {
                  LIBGL_ALWAYS_SOFTWARE = "1";
                  LIBGL_DRIVERS_PATH = "${pkgs.mesa}/lib:${pkgs.mesa}/lib/dri";
                  __EGL_VENDOR_LIBRARY_FILENAMES =
                    "${pkgs.mesa}/share/glvnd/egl_vendor.d/50_mesa.json";
                };
              };

              systemd.services."getty@tty1".enable = false;
              systemd.services."autovt@tty1".enable = false;
              services.dbus.enable = true;
              services.seatd.enable = true;
              services.openssh = {
                enable = true;
                authorizedKeysInHomedir = true;
                # Disable password and keyboard-interactive authentication
                hostKeys = [
                  {
                    bits = 4096;
                    openSSHFormat = true;
                    path = "/etc/ssh/ssh_host_rsa_key";
                    rounds = 100;
                    type = "rsa";
                  }
                  {
                    comment = "root@thinkpad";
                    path = "/etc/ssh/ssh_host_ed25519_key";
                    rounds = 100;
                    type = "ed25519";
                  }
                ];
                # perms for remote login via ssh server for other users only with accepted auth keys
                settings = {
                  PasswordAuthentication = false;
                  #KbdInteractiveAuthentication = false;
                  # PermitRootLogin =
                  #   "no"; # Optional: disable root login for security
                };
              };
              # virtio drivers
              #services.nscd.enable = false;
              #nss modules
              # for serial port
              users.defaultUserShell = pkgs.bash;
              # comment out after chpasswd
              users.users.root.openssh.authorizedKeys.keys = [
                ''
                  ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEQXovfUEA6aMmLcV6pMpcPxcBO4lRtcp95lw3v3aAWj root@nixos
                ''
              ];
              # users.users.root = {
              #   initialHashedPassword =
              #     "$6$wPzTBPFq7Z0vOKJZ$IBwYESQq52NQu.42eauTeNGSiIhTSgOz3biMWAcf/OMeG8RoNRGjBDt4uADQRrPdGu43w59383HXKP.4iQgNk0";
              # };
              # users.users.root.initialPassword = "test";
              # users.users.root.openssh.authorizedKeys.keys = [
              #   "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEQXovfUEA6aMmLcV6pMpcPxcBO4lRtcp95lw3v3aAWj root@nixos"
              # ];
              #security.polkit.enable = false;
              systemd.tmpfiles.rules = [
                "c /dev/dri/card0 0660 root video"
                "c /dev/dri/renderD128 0660 root video"
              ];

              # aythkeys for remote logins, on a server etc.
              # lets fix the local login passwd
              # for modding from vm and running the home-manager
              # Mount by explicit labels we just defined

              users.groups.users.gid = 100;
              users.users.xameer = {
                uid = 1000;
                isNormalUser = true;
                home = "/home/xameer";
                # persistence of systems' hm service
                linger = true;
                group = "users";
                #shell = pkgs.bash;
                extraGroups = [ "wheel" "dialout" "tty" "video" "seatd" ];
                openssh.authorizedKeys.keys =
                  let
                    authorizedKeys = pkgs.fetchurl {
                      url = "https://github.com/0xameer.keys";
                      sha256 = "nNDrcH7DOiJOgIE4dfjMkkL13JvOhqctDC95iMJcGRc=";
                    };
                  in
                  pkgs.lib.splitString "\n" (builtins.readFile authorizedKeys);
              };
              home-manager.users.xameer = {
                home.username = "xameer";
                home.homeDirectory = "/home/xameer";
                #manual.manpages.enable = false;
                programs.home-manager.enable = true;
              };

            };
          }] ++ [
            # test-modules
            ./sys/hardware-vm.nix
            ./sys/partition-vm.nix
            ./sys/display.nix
            ./sys/networking.nix
          ];
        };
        # HOST
        thinkpad = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs system nixgl unstable rycee-nurpkgs nix2container
              lix-module;
          };
          modules = sharedModules;
        };

      };

      packages = forAllSystems (system:
        let

        in {

          linuxVM = self.nixosConfigurations.linuxVM.config.system.build.vm;
          # tests that involve interacting with the NixOS system itself
          # use cabal2nix
          #test = pkgs.testers.runNixOSTest ./vm.nix;
          # container = pkgs.dockerTools.buildLayeredImage {
          #   name = "cowsay-hello-world";
          #   tag = "latest";
          #   contents = [ pkgs.cowsay ];
          #   config.Cmd = [ "cowsay" "hello" "world" ];
          # };

          amuse = nix2containerPkgs.nix2container.buildImage {
            name = "amuse";
            fromImage = ubuntu;
            copyToRoot = pkgs.buildEnv {
              name = "amusing-layer";
              paths = [ pkgs.gnumake ];
              pathsToLink = [ "/bin" ];
            };
          };

          #default = servicesMod.config.outputs.package;
          #test = self.packages.${system}.${packageName};
          ci = self.devShells.${system}.default.ci;
          devenv-up = self.devShells.${system}.default.config.procfileScript;
          devenv-test = self.devShells.${system}.default.config.test;
        });

      devShells = forAllSystems (system:
        let

          rustProfile = pkgs.rust-bin.selectLatestNightlyWith (toolchain:
            toolchain.default.override {
              extensions = [
                "rust-src"
                "rust-analyzer"
                "rustc"
                "cargo"
                "clippy"
                "rustfmt"
                "llvm-tools-preview"
              ];
              targets = [ "wasm32-unknown-unknown" ];
            });

          pkgs = nixpkgsFor.${system};
          neededPkgs = with pkgs; [
            zsh
            zlib
            rustc
            openssl
            pkg-config

            python312Full
            pkgs.openssl.dev
            u-config
            rust-bindgen
            rust-cbindgen
            wasm-bindgen-cli_0_2_100
            bashInteractive
            dbus
            #cargo-web
            cargo-dist
            cargo-tarpaulin
            # why just one?
            cargo
          ];

        in
        {

          # build OS shell, nocc no nixpkgs used here
          dot = pkgs.mkShellNoCC {
            buildInputs = with pkgs; [
              bashInteractive

              (writeScriptBin "dot-clean" ''
                nix-collect-garbage -d --delete-older-than 10d
              '')
              (writeScriptBin "dot-release" ''
                tag="$(date +%Y).$(expr $(date +%m) + 0).$(expr $(date +%d) + 0)"
                git tag -m "$tag" "$tag"
                git push --tags
                goreleaser release --clean
              '')
              (writeScriptBin "dot-sync" ''
                git pull --rebase origin main
                nix flake update
                dot-clean
                dot-apply
              '')
              (writeScriptBin "dot-apply" ''
                if test $(uname -s) == "Linux"; then
                  sudo nixos-rebuild switch --flake .# --impure
                fi
                if test $(uname -s) == "Darwin"; then
                  nix build "./#darwinConfigurations.$(hostname | cut -f1 -d'.').system"
                  ./result/sw/bin/darwin-rebuild switch --flake .
                  fi
              '')

            ];
          };

          # scShell = devenv.lib.mkshell {
          #   inherit inputs pkgs;
          #   #venvDir = "./.venv";
          #   modules = [{
          #     languages.scala = {
          #       enable = true;
          #       mill.enable = true;
          #       sbt.enable = true;
          #     };
          #     enterShell = ''
          #       export SCALA_HOME=${pkgs.scala}/lib/scala-3.3.3
          #       export PATH=$SCALA_HOME/bin:$PATH
          #     '';
          #   }];
          # };
          goShell = devenv.lib.mkShell {
            inherit inputs pkgs;
            modules = [{
              languages.go.enable = true;

            }];
          };

          pyShell = devenv.lib.mkShell {
            inherit inputs pkgs;

            #venvDir = "./.venv";
            modules = [{

              dotenv = { disableHint = true; };
              languages.dart.enable = false;
              languages.python = {
                enable = true;
                #              venv.enable = true;
                #               venv.requirements = ./requirements.txt;
                #               poetry.enable = true;
                uv = {
                  enable = true;
                  # i use zsh not bash, but i can with
                  # nix develop --impure -c $SHELL ? Nope
                  # sync.enable = true;
                  # sync.allExtras = true;
                };

              };
              #"sqlite:.devenv/nix-eval-cache.db";
              #env.DATABASE_URL = config.secretspec.secrets.DATABASE_URL;

              packages = with pkgs;

                [

                  #test  python.pkgs.venvShellHook
                  poetry
                  jupyter
                  httpfs2
                  snowflake-cli
                  openssl
                  localstack
                  streamlit
                  spark
                  openjdk
                  hadoop
                  bashInteractive
                  airlift
                  azure-cli
                  # netdata
                  # netdataCloud
                  #apache-airflow
                  #all unfree
                  #snowsql
                  #databricks-sql-cli
                  #databricks-cli
                  #dbx
                  azure-cli-extensions.databricks
                  # (python3.withPackages (ps:
                  #   with ps; [
                  #     #jedi-language-server
                  #     #jedit
                  #     #epc
                  #     #python-lsp-server
                  #     eaf-install
                  #     my-python-packages
                  #     #python-lsp-server
                  #     # databricks azure/aws
                  #     docstring-to-markdown
                  #     azure-storage-blob
                  #     azure-identity
                  #     databricks-sql-connector
                  #     databricks-cli
                  #     papermill
                  #     #comment-parser
                  #     # pysail
                  #     #unfree
                  #     #databricks-connect
                  #     # airflow

                  #     wheel # for building pip packages
                  #     jupyter
                  #     jupyterlab
                  #     boto3
                  #     mrjob
                  #     requests
                  #     llm
                  #     py4j
                  #     #deltaspark
                  #     spark
                  #     findspark
                  #     netdata-pandas
                  #     #deltalake
                  #     duckdb
                  #     awswrangler
                  #     pandas
                  #     gdown
                  #     dask
                  #     streamlit
                  #     #llm-ls
                  #     #jupyterlab-widgets
                  #     #widgetsnbextension
                  #     ipykernel
                  #     pipx
                  #     streamlit
                  #     ibis
                  #     torch
                  #     matplotlib
                  #     seaborn
                  #     #ibis-framework
                  #     #(nixpkgs_2305.python310.withPackages (ps: [ ps.torch ]))
                  #     #vllm
                  #     #deltalake
                  #     pylint
                  #     pyspark
                  #     snowflake-connector-python
                  #     #TODO
                  #     # (ps.buildPythonPackage rec {
                  #     #   pname = "delta-spark";
                  #     #   version = "YOUR_DESIRED_VERSION";
                  #     #   src = pkgs.fetchPypi {
                  #     #     inherit pname version;
                  #     #     sha256 = "REPLACE_WITH_UPSTREAM_SHA256";

                  #     #   };
                  #     #   propagatedBuildInputs = [ ps.pyspark ];
                  #     #   doCheck = false;
                  #     # })
                  #   ]

                  # ))
                ];
              # pre-commit
              pre-commit.hooks = {
                isort.enable = true;
                black.enable = true;
                pylint.enable = true;
                ruff = {
                  enable = true;
                  # entry =
                  #   lib.mkForce "${pkgs.ruff}/bin/ruff --fix --ignore=E501";
                };
              };
              enterShell = ''
                export SPARK_HOME=${pkgs.spark}
                export JAVA_HOME=${pkgs.openjdk}
                export PYTHONPATH=$SPARK_HOME/python:$SPARK_HOME/python/build:$PYTHONPATH
                export SPARK_DAEMON_JAVA_OPTS="-Dspark.eventLog.enabled=true -Dspark.history.fs.logDirectory=$sparkHistoryDir -Dspark.history.provider=org.apache.spark.deploy.history.FsHistoryProvider -Dspark.history.fs.cleaner.enabled=true -Dspark.history.fs.cleaner.interval=2d"
                export SPARK_HISTORY_OPTS="-Dspark.eventLog.enabled=true -Dspark.history.fs.logDirectory=$sparkHistoryDir -Dspark.history.provider=org.apache.spark.deploy.history.FsHistoryProvider -Dspark.history.fs.cleaner.enabled=true -Dspark.history.fs.cleaner.interval=2d"
                export HADOOP_HOME=${pkgs.spark}/opt/hadoop
                export PATH=$PATH:$JAVA_HOME/bin:$SPARK_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin
                export HADOOP_OPTS="$HADOOP_OPTS -Djava.library.path=$HADOOP_HOME/lib/native"
                export HADOOP_COMMON_LIB_NATIVE_DIR="$HADOOP_HOME/lib/native/"
                export SPARK_MASTER_HOST="thinkpad"
                export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:${
                  pkgs.lib.makeLibraryPath [
                    pkgs.spark
                    pkgs.openjdk
                    pkgs.hadoop
                    pkgs.zlib
                    pkgs.openssl
                  ]
                };
                #   export
                #   PIP_PREFIX=$(pwd)/_build/pip_packages #Dir where built packages are stored
                # export PYTHONPATH="$PIP_PREFIX/${pkgs.python3.sitePackages}:$PYTHONPATH"
                # export PATH="$PIP_PREFIX/bin:$PATH"
                # unset SOURCE_DATE_EPOCH

              '';

            }];
          };

          hsShell = devenv.lib.mkShell {
            inherit inputs pkgs;

            modules = [{

              languages.haskell = {
                enable = true;
                package =
                  pkgs.haskell.compiler.ghc984; # Replace 8107 with your desired GHC version
                #languageServer = unstable.haskell-language-server;
                #withHoogle = true;
              };
              #remove with if error
              #services.hoogle.enable = true;
              # fod allows caching rebuilds , not ifd, sandboxed for mkDerivation
              packages = with pkgs.haskellPackages;
                [
                  #hie-core
                  #A Haskell backend kernel for the Jupyter project
                  haskell-language-server
                  ihaskell
                  # spark data
                  #krapsh
                  #sparkle
                  # end of spark data
                  hakyll-convert
                  Cabal-hooks
                  zlib
                  #Hastodon
                  #borsh
                  #circleci-cli
                  #cabal-toolkit
                  autoexporter
                  Frames
                  dataframe
                  #analyze
                  cpython
                  #llvm-codegen
                  # Agda
                  # agda2hs
                  # agda2lagda
                  # hsc2hs
                  # make more shells with less pkgs
                  #HaPy
                  #pyffi
                  #hruby
                  #hubris
                  #agda-snippets
                  #agda-snippets-hakyll
                  #agda-language-server
                  #blagda
                  #PandocAgda
                  #hakyll-agda

                  # jailbreak
                  #langchain-hs
                  #static-ls
                  #splitmix
                  #(haskell.lib.doJailbreak haskellPackages.pandoc-logic-proof)
                  QuickCheck
                  # iohk depends on compat try later
                  #nix-tools
                  implicit-hie
                  hasktags
                  #pandoc-types
                  pandoc-cli
                  #hspec-expectations
                  #hspec-formatter-github
                  #hspec-need-env
                  #hspeck-setup
                  #hspeck-golden
                  # also available in nixpkgs

                  jailbreak-cabal
                  unstable.cabal-install
                  cabal2nix
                  hoogle
                  hindent
                  stylish-haskell
                  #stack
                  cabal2nix
                  #summoner-tui
                  #turtle
                  #project modules
                  #base
                  # no cabal deps here let em be in cabal files
                  # extensions
                  # random
                  # tasty-bench
                  # tasty-discover
                  # tasty
                  hspec
                  #stackage-cli
                  #hackage modules need be loeaded
                  hlint
                  #liquidhaskell-cabal
                ] ++ [
                  pkgs.zlib
                  pkgs.agda
                  #pkgs.ruby
                  pkgs.agdaPackages.generics
                  pkgs.agdaPackages.standard-library
                  pkgs.agdaPackages.agda-prelude
                  pkgs.binutils
                  pkgs.gmp
                  pkgs.ncurses
                  pkgs.pkg-config
                  pkgs.ghciwatch
                  pkgs.libz
                  pkgs.ghcid

                ];
              #inputsFrom = builtins.attrValues self.packages.${system};
              #git-hooks.hooks.fourmolu.settings.defaultExtensions = [ "lhs" "hs" ];
              pre-commit.hooks = {
                fourmolu = {
                  enable = true;
                  #settings.defaultExtensions = [ "lhs" "hs" ];
                };
              };
              # loading of direnv doesn't complete with this
              # for  cabal install --enable-profiling
              enterShell = ''
                  export STACK_HOME = ${pkgs.stack}/bin/stack
                  export
                  PKG_CONFIG_PATH="${pkgs.zlib}/lib/pkgconfig:"${pkgs.haskellPackages.zlib}/lib/pkgconfig":${pkgs.gmp}/lib/pkgconfig:${pkgs.ncurses}/lib/pkgconfig";
                export C_INCLUDE_PATH = "${pkgs.zlib}/include:${pkgs.gmp}/include:${pkgs.ncurses}/include";
                export  LIBRARY_PATH = "${pkgs.zlib}/lib:${pkgs.gmp}/lib:${pkgs.ncurses}/lib:${pkgs.libz}/lib:$LIBRARY_PATH";

                export LD_LIBRARY_PATH = $LD_LIBRARY_PATH:$ {
                  pkgs.lib.makeLibraryPath [
                  pkgs.pkg-config
                  pkgs.binutils
                  pkgs.gmp
                  pkgs.libz
                  pkgs.ncurses
                  pkgs.zlib
                  pkgs.openssl
                  ]
                  };

              '';
            }];
          };
          # monitor infra
          rktShell = devenv.lib.mkShell {
            inherit inputs pkgs;
            modules = [{ languages.racket.enable = true; }];
          };
          # programming envs for emacs
          # devenv hooks for emacs
          rsShell = devenv.lib.mkShell {
            inherit inputs pkgs;

            modules = [{
              languages.rust = {
                enable = true;
                rustflags = "-Z macro-backtrace";
                #mold.enable = true;
                channel = "nightly";
                # "'cfg(target_os = " hermit ")' hermit"
                targets =
                  [ "x86_64-unknown-linux-gnu" "wasm32-unknown-unknown" ];
                components = [
                  "rustc"
                  "cargo"
                  "clippy"
                  "rustfmt"
                  "rust-analyzer"
                  "llvm-tools-preview"
                ];
                #mold.enable = false;
                toolchain = { };
              };

              difftastic.enable = true;
              #devcontainer.enable = true;

              pre-commit.hooks = {
                clippy.enable = true;
                #alejandra.enable = false;
                cargo-check.enable = true;
                clippy.packageOverrides.cargo = pkgs.cargo;
                #clippy.packageOverrides.clippy = tools.clippy;
                clippy.settings.allFeatures = true;
                rustfmt.enable = true;

              };

              enterTest = ''
                cargo test --all
              '';

              scripts.test-cli-integration.exec = ''
                # Build the CLI for integration tests
                cargo build --release
                export PATH = "$PWD/target/release:$PATH"

                  # Run CLI integration tests
                  bash tests/cli-integration.sh
              '';

              processes = { backend.exec = "cargo watch -x run"; };

              packages = with pkgs; [
                dbus
                cargo
                cargo-c
                crates-tui
                cargo-expand
                #chit
                cargo-nextest
                cargo-llvm-cov
                cargo-dephell
                #rhack
                graphviz
                zsh
                just
                zlib
                python312Full
                pkg-config
                openssl.dev
                #xonsh
                micromamba
                # for wrappyn python
                maturin
                python312Packages.conda
                # for testing rust gen python
                python312Packages.pytest
                cargo-llvm-cov
                #python312Packages.conda-inject
                #python312Packages.libmambapy
                #python312Packages.conda-libmamba-solver
                capnproto-rust
                flutter_rust_bridge_codegen
                rust-cbindgen
                rust-bindgen
                rustup
                rust-script
                wasm-pack
                llvmPackages.bintools-unwrapped

              ];
              env.NIX_LD_LIBRARY_PATH =
                "${pkgs.lib.makeLibraryPath neededPkgs}";
              enterShell =
                " export CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_LINKER=${pkgs.llvmPackages.clangUseLLVM}/bin/clang";

              #enterTest = "";
            }];
          };
          wasmShell = pkgs.mkShell.override
            {
              #getting compiler with c codegen support see also for ghcjs
              # pkgsCross.ghcjs.stdenv.targetPlatform
              # or simply haskell.compiler.ghcjs
              stdenv = pkgs.stdenvAdapters.useMoldLinker pkgs.clangStdenv;
            }
            {
              packages = with pkgs;
                [
                  bashInteractive
                  zsh
                  hut
                  zlib
                  cargo-c
                  rust-cbindgen
                  wasm-pack
                  llvmPackages.bintools-unwrapped
                  #llvmPkgs.lldClang.bintools

                ] ++ [ rustProfile ];
              LD_LIBRARY_PATH = "$LD_LIBRARY_PATH:${
                builtins.toString (pkgs.lib.makeLibraryPath neededPkgs)
              }";
              RUSTC_LINKER = "${pkgs.llvmPackages.clangUseLLVM}/bin/clang";
              RUSTFLAGS = "-C linker=wasm-ld";
            };
          # hooks re configured to work with emacs only not in term
          default = devenv.lib.mkShell {
            inherit inputs pkgs;
            #
            modules = [
              ({ pkgs, config, ... }: {
                languages.nix.enable = true;
                #inputs.git-hooks.configPath = ".pre-commit-config.yaml";
                pre-commit.hooks = {
                  nixpkgs-fmt.enable = true;
                  yamllint.enable = true;
                };

                packages = with pkgs; [ zsh ];
              })
            ];
          };
        });
    };
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.05";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix.url = "github:ryantm/agenix";

    nixos-hardware = {
      url = "github:Nixos/nixos-hardware/master";
      #inputs.nixpkgs.follows = "nixos";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # {lix-module}: partial nix exression
    lix-module = {
      url =
        "https://git.lix.systems/lix-project/nixos-module/archive/main.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.lix.follows = "lix";
    };
    lix = {
      url = "https://git.lix.systems/lix-project/lix/archive/main.tar.gz";
      flake = false;
    };

    hercules-ci-agent.url = "github:hercules-ci/hercules-ci-agent/master";
    arion.url = "github:hercules-ci/arion";
    opsops = { url = "github:vst/opsops"; };
    #k3s
    mvn2nix.url = "github:fzakaria/mvn2nix";
    nixidy = {
      url = "github:arnarg/nixidy";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rust-overlay.url = "github:oxalica/rust-overlay";
    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-on-droid = {
      url = "github:nix-community/nix-on-droid/release-24.05";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    nixopts-search = {
      url = "github:Tom-Hubrecht/nixopts-search";
      flake = false;
    };
    talhelper.url = "github:budimanjojo/talhelper";

    #nixpkgs-iproute2-ifd.url = "github:nixos/nixpkgs/pull/242453/head";
    #  adblock-unbound = {
    #   url = "github:MayNiklas/nixos-adblock-unbound";
    #   inputs = { adblockStevenBlack.follows = "adblockStevenBlack"; };
    # };
    # adblockStevenBlack = {
    #   url = "github:StevenBlack/hosts";
    #   flake = false;
    # };
    impermanence.url = "github:nix-community/impermanence";
    fenix = {
      url = "github:nix-community/fenix";
      inputs = { nixpkgs.follows = "nixpkgs"; };
    };
    compose2nix.url = "github:aksiksi/compose2nix";
    compose2nix.inputs.nixpkgs.follows = "nixpkgs";
    ddnPkg.url = "github:hasura/ddn-cli-nix";
    # home-manager, used for managing user configuration

    nixgl = {
      url = "github:guibou/nixGL";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rycee-nurpkgs = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # gnvim = {
    #   url = "github:Gako358/neovim";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pre-commit-hooks.url = "github:cachix/git-hooks.nix";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-25.05";
      # The `follows` keyword in inputs is used for inheritance.
      # Here, `inputs.nixpkgs` of home-manager is kept consistent with
      # the `inputs.nixpkgs` of the current flake,
      # to avoid problems caused by different versions of nixpkgs.
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur.url = "github:nix-community/NUR";
    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix2container.url = "github:nlewo/nix2container";
    devenv = {
      url = "github:cachix/devenv";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
