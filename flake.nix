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
    , nixos-cli
    , sops-nix
    , windscribe-bin
    , impermanence
    , nix2container
    , ddnPkg
    , init-freedom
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
      # forAllSystems = function:
      #   genAttrs [ "x86_64-linux" ]
      #     (system: function nixpkgs.legacyPackages.${system});
      # replace import nixpkgs with cached nixpkgs ie legacy
      forAllSystems = nixpkgs.lib.genAttrs nixpkgs.lib.platforms.unix;
      configArgs = {
        inherit inputs;
        nix-config = self;
        pkgs-stable = inputs.nixpkgs-stable.legacyPackages.${system};
      };

      nameOf = path:
        replaceStrings [ ".nix" ] [ "" ] (baseNameOf (toString path));
      unstable = import nixpkgs-unstable {
        inherit system;
        config.allowBroken = true;

      };
      overlays = [
        #Not a priroty at this stage
        #(import ./postgrest.nix)
        #(prev: final: { local = import ./pkgs { inherit pkgs; }; })
        devenv.overlays.default
        emacs-overlay.overlays.default
        (final: prev: { inherit (nur.repos) instantos; })
        nur.overlays.default
        nixgl.overlay
      ];
      hsPkgs = pkgs.haskellPackages;
      packageName = "hsApp"; # Add package name
      jailbreakUnbreak = pkg:
        pkgs.haskell.lib.doJailbreak (pkg.overrideAttrs (_: { meta = { }; }));
      ddn = ddnPkg.packages.${system}.default;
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
        config.allowUnfree = true;
        config.allowBroken = true;
      };
      haskellPackages = unstable.haskell.packages.ghc928;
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
      nixosModules.vm = { inputs, unstable, config, ... }: {

        # # Make VM output to the terminal instead of a separate window
        # virtualisation.vmVariant.virtualisation.graphics = false;
        system.stateVersion = "25.05";
        imports = [
          ./sys/runner.nix
          ./sys/monitor.nix
          inputs.sops-nix.nixosModules.sops
        ];
        #configFile = /etc/gitlab-runner/config.toml;
        services.gitlab-runner2.enable = true;
        services.gitlab-runner2.registrationConfigFile =
          /etc/gitlab-runner/config.toml;
        systemd.services.gitlab-runner.path = [ "/run/wrappers" ];
        sops.secrets.k3s_token = { sopsFile = ./secrets.yaml; };

        services.k3s = {
          enable = true;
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
        services.k3s.manifests.nginx.content = [
          {
            apiVersion = "v1";
            kind = "Pod";
            metadata = {
              name = "nginx";
              labels."app.kubernetes.io/name" = "proxy";
            };
            spec.containers = [{
              name = "nginx";
              image = "nginx:stable";
              ports = [{
                containerPort = 80;
                name = "http-web-svc";
              }];
            }];
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata.name = "nginx-service";
            spec = {
              selector."app.kubernetes.io/name" = "proxy";

              ports = [{
                name = "name-of-service-port";
                protocol = "TCP";
                port = 80;
                targetPort = "http-web-svc";
              }];
            };
          }
        ];
        environment.systemPackages = with pkgs; [
          pulumi
          pass
          oath-toolkit
          #(builtins.getFlake "github:budimanjojo/talhelper")
          # talosctl
          # talhelperPkg
          # kubectl
          # kubernetes-helm
          # clusterctl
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
          # sharedDirectories = {
          #   keys = {
          #     source = "/etc/ssh";
          #     target = "/etc/ssh";
          #   };
          # };
          virtualisation.graphics = false;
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
          users.mutableUsers = false;
          users.users.root.hashedPassword = "";

          virtualisation = {
            memorySize = 4096;
            cores = 2;
            # forwardPorts = [{
            #   from = "host";
            #   host.port = 22;
            #   guest.port = 22;
            # }];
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
        # diskoScript=$(nix-build -E "((import <nixpkgs> {}).nixos [ ./configuration.nix ]).diskoScript")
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
          modules = [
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

        # HOST
        thinkpad = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs system unstable rycee-nurpkgs nix2container;
          };
          modules = [
            sops-nix.nixosModules.sops
            ./configuration.nix
            init-freedom.nixosModules.s6-init
            (import ./overlays)

            nixos-cli.nixosModules.nixos-cli
            {
              services.nixos-cli = {
                enable = true;
                # Other configuration for nixos-cli
              };
            }
            # make home-manager as a module of nixos
            # so that home-manager configuration will be deployed automatically when executing `nixos-rebuild switch`
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.sharedModules = [ sops-nix.homeManagerModules.sops ];
              home-manager.extraSpecialArgs = {
                flake-inputs = inputs // { inherit nixpkgsFor; };
                inherit inputs rycee-nurpkgs system unstable nixgl;
              };
              home-manager.backupFileExtension = "hm-backup";

              home-manager.users.xameer = import ./home.nix;
            }
          ];
        };

      };
      packages = forAllSystems (system: {
        linuxVM = self.nixosConfigurations.linuxVM.config.system.build.vm;
        # tests that involve interacting with the NixOS system itself
        # use cabal2nix
        #test = pkgs.testers.runNixOSTest ./vm.nix;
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
          pkgs = nixpkgsFor.${system};
          neededPkgs = with pkgs; [
            zsh
            # why just one?
            cargo
          ];
        in
        {
          #packages.${packageName} = haskellPackages.callCabal2nix packageName self rec {};
          # packages.${packageName} = pkgs.haskell.lib.overrideCabal mypackage (old: {
          #  enableSharedExecutables = false;
          #   enableSharedLibraries = false;
          #   configureFlags = [
          #     "--ghc-option=-optl=-static"
          #     "--extra-lib-dirs=${pkgs.gmp6.override { withStatic = true; }}/lib"  # <- Added for libgmp
          #     "--extra-lib-dirs=${pkgs.zlib.static}/lib" # <- Added for zlib
          #     "--extra-lib-dirs=${pkgs.libffi.overrideAttrs (old: { dontDisableStatic = true; })}/lib" # <- Added for libffi
          #     "--extra-lib-dirs=${pkgs.ncurses.override { enableStatic = true; }}/lib" # <- Added for libcurses
          #   ];
          # });
          # also for buildbox and nanlibs on riscv
          # copy-over-ssh = rec {
          #   name = "copy-over-ssh";
          #   source = builtins.readFile ./hm.copy-over-ssh.sh;
          #   script = (pkgs.writeShellScriptBin name source).overrideAttrs
          #     (old: {
          #       buildCommand = ''
          #         ${old.buildCommand}
          #          patchShebangs $out'';
          #     });
          #   buildInputs = [ riscv-toolchain.newlib-nano ];
          # };
          # git-flow does nothing like that.
          #  dot-sync linear, cleaner commit history without merge commits.
          # droid = pkgs.mkShellNoCC {
          #   #writescriptbin
          # };
          dot = pkgs.mkShellNoCC {
            buildInputs = with pkgs; [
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
          pyShell = devenv.lib.mkShell {
            inherit inputs pkgs;

            modules = [{
              languages.python = {
                enable = true;
                uv = {
                  enable = true;
                  sync.enable = true;
                };
                venv = {
                  enable = true;
                  #requirements =
                };
              };

              packages = with pkgs;
                [
                  (python3.withPackages (ps:
                    with ps; [
                      wheel # for building pip packages
                      jupyter
                      pip
                      snowflake-connector-python
                    ]))
                ];
              # pre-commit

              enterShell = ''
                 export LD_LIBRARY_PATH=$NIX_LD_LIBRARY_PATH
                NIX_LD_LIBRARY_PATH = lib.makeLibraryPath [ stdenv.cc.cc openssl zlib ];
                         #LD_LIBRARY_PATH=${pkgs.zlib}/lib:$LD_LIBRARY_PATH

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
                  unstable.haskell.compiler.ghc98; # Replace 8107 with your desired GHC version
                languageServer = unstable.haskell-language-server;
                #withHoogle = true;
              };
              #remove with if error
              #services.hoogle.enable = true;
              packages = with haskellPackages;
                [
                  #hie-core
                  implicit-hie
                  hasktags
                  hspec-expectations
                  hspec-formatter-github
                  hspec-need-env
                  hspeck-setup
                  hspeck-golden
                  #haskell-language-server
                  unstable.cabal-install
                  cabal2nix
                  hoogle
                  hindent
                  stylish-haskell
                  #stack
                  cabal2nix
                  summoner-tui
                  turtle
                  #project modules
                  #base
                  extensions
                  random
                  tasty-bench
                  tasty-discover
                  tasty
                  #hackage modules need be loeaded
                  hlint
                  #liquidhaskell-cabal
                ] ++ [ pkgs.zlib ];
              #inputsFrom = builtins.attrValues self.packages.${system};
              #git-hooks.hooks.fourmolu.settings.defaultExtensions = [ "lhs" "hs" ];
              pre-commit.hooks = {
                fourmolu = {
                  enable = true;
                  #settings.defaultExtensions = [ "lhs" "hs" ];
                };
              };
              # loading of direnv doesn't complete with this
              enterShell = ''
                export LD_LIBRARY_PATH=${pkgs.zlib}/lib:$LD_LIBRARY_PATH
              '';
            }];
          };
          # devenv hooks for emacs
          rsShell = devenv.lib.mkShell {
            inherit inputs pkgs;

            modules = [{
              languages.rust = {
                enable = true;
                channel = "nightly";
                # "'cfg(target_os = " hermit ")' hermit"
                targets = [ "x86_64-unknown-linux-gnu" ];
                components =
                  [ "rustc" "cargo" "clippy" "rustfmt" "rust-analyzer" ];
                mold.enable = true;
                toolchain = { };
              };

              env = { };
              #
              # packages = {
              #   licensei = pkgs.buildGoModule rec {
              #     pname = "licensei";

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
              processes = { backend.exec = "cargo watch -x run"; };
              # services.postgres = {
              #   enable = true;
              #   package = pkgs.postgresql_15;
              #   initialDatabases = [{ name = "rentirement"; }];
              #   extensions = extensions: [ ];
              # };
              env.NIX_LD = pkgs.lib.fileContents
                "${pkgs.stdenv.cc}/nix-support/dynamic-linker";
              packages = with pkgs; [ cargo zsh zlib rust-script ];
              env.NIX_LD_LIBRARY_PATH =
                "${pkgs.lib.makeLibraryPath neededPkgs}";
              enterShell = ''
                shellhook = "
                                     RUST_SRC_PATH = pkgs.rustPlatform.rustLibSrc;
                                     RUST_BACKTRACE=full;
                                     exec zsh
                                     export LD_LIBRARY_PATH="$LD_LIBRARY_PATH:${
                                       pkgs.lib.makeLibraryPath [
                                         #alsaLib
                                       ]
                                     }"
                                      LD_LIBRARY_PATH=$NIX_LD_LIBRARY_PATH

                                      ";
              '';
              #enterTest = "";
            }];
          };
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

                # https://github.com/NixOS/nix/issues/6677
                # enterShell = ''
                #   export PS1='\n\[\033[1;32m\][nix-shell:\w]\$\[\033[0m\] '
                # '';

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

    nix-on-droid = {
      url = "github:nix-community/nix-on-droid/release-24.05";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    nixopts-search = {
      url = "github:Tom-Hubrecht/nixopts-search";
      flake = false;
    };
    #talhelper.url = "github:budimanjojo/talhelper";
    windscribe-bin = {
      url = "github:itzderock/windscribe-nix"; # Or path:/path/to/local/repo
      inputs.nixpkgs.follows = "nixpkgs";
    };
    init-freedom.url = "github:m-bdf/nixos-init-freedom";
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

    nixos-cli.url = "github:water-sucks/nixos";
    nixgl = {
      url = "github:guibou/nixGL";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rycee-nurpkgs = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
    ihaskell.url = "github:IHaskell/IHaskell";
    ihaskell.flake = false;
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
