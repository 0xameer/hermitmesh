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
    , nixos-hardware
    , opsops
    , arion
    , nixvim
    , hercules-ci-agent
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

      # (pkgs.python3Packages.buildPythonPackage rec {
      #   name = "package2";
      #   src = pkgs.fetchFromGitHub {
      #     owner = "owner2";
      #     repo = "repo2";
      #     rev = "commit-or-tag";
      #     sha256 = "hash";
      #   };
      # });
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
          system.stateVersion = "25.05";
          imports = [
            ./sys/runner.nix
            ./sys/monitor.nix
            ./zecrets.nix
            inputs.sops-nix.nixosModules.sops
          ];
          # fix gitlab runner name has to be same as specified in secrets.yaml
          registrationConfigFile =
            config.sops.secrets.gitlab-runner-reg-config.path;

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
            nixos-hardware.nixosModules.lenovo-thinkpad-p52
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
              home-manager.sharedModules = [
                sops-nix.homeManagerModules.sops
                inputs.nixvim.homeModules.nixvim
              ];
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

      packages = forAllSystems (system:
        let

        in {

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
            bashInteractive
            dbus
            cargo-dist
            cargo-tarpaulin
            # why just one?
            cargo
          ];

        in
        {
          #   ci = pkgs.mkShell {
          #   ENVIRONMENT = "prod";
          #   OUT_URL = "https://schonfinkel.github.io/";
          #   IS_CI = "1";
          #   DOTNET_ROOT = "${dotnet}";
          #   DOTNET_CLI_TELEMETRY_OPTOUT = "1";
          #   LANG = "en_US.UTF-8";
          #   buildInputs = [
          #     dotnet
          #     customEmacs
          #     texenv
          #   ] ++ tooling;
          # };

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
          ciShell = devenv.lib.mkShell {
            inherit inputs pkgs;
            modules = [
              ({ pkgs, lib, ... }: {
                # packages = [
                #   dotnet
                #   texenv
                # ] ++ tooling;

                # env = {
                #   ENVIRONMENT = "dev";
                #   DOTNET_ROOT = "${dotnet}";
                #   DOTNET_CLI_TELEMETRY_OPTOUT = "1";
                #   LANG = "en_US.UTF-8";
                #   PLANTUML_PATH = "${pkgs.plantuml}";
                # };

                scripts = {
                  build.exec = "just build";
                  graph.exec = "just graph";
                  clean.exec = "just clean";
                  publish.exec = "just publish";
                };

                enterShell = ''
                  echo "Starting environment..."
                '';
              })
            ];
          };
          scShell = devenv.lib.mkshell {
            inherit inputs pkgs;
            #venvDir = "./.venv";
            modules = [{
              languages.scala = {
                enable = true;
                mill.enable = true;
                sbt.enable = true;
              };
              enterShell = ''
                export SCALA_HOME=${pkgs.scala}/lib/scala-3.3.3
                export PATH=$SCALA_HOME/bin:$PATH
              '';
            }];
          };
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
                let
                  eaf-install = pkgs.writeShellScriptBin "my-python-script" ''
                    export LD_LIBRARY_PATH=$NIX_LD_LIBRARY_PATH
                    exec ${pkgs.python3}/bin/python3 /home/xameer/clone/dot/emacs.d/scripts/eaf-intsall.py "$@"
                  '';
                  my-python-packages = (python3.withPackages (ps:
                    with ps; [
                      # for runtime
                      # epc
                      #python-lsp-server
                      #jedi-language-server
                      #for webkit
                      korvus
                      psycopg
                      psycopg-pool
                      langchain
                      pgcat
                      postgresml-django
                      pandas
                      requests
                      sexpdata
                      tld
                      pyqt6
                      #pyqt5-webkit
                      pyqt6-sip
                      pyqt6-webengine
                      epc
                      lxml # for eaf
                      qrcode # eaf-file-browser
                      pysocks # eaf-browser
                      pymupdf # eaf-pdf-viewer
                      pypinyin # eaf-file-manager
                      psutil # eaf-system-monitor
                      retry # eaf-markdown-previewer
                      markdown
                    ]));

                in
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
                  (python3.withPackages (ps:
                    with ps; [
                      jedi-language-server
                      jedit
                      epc
                      python-lsp-server
                      eaf-install
                      my-python-packages
                      python-lsp-server
                      # databricks azure/aws
                      docstring-to-markdown
                      azure-storage-blob
                      azure-identity
                      databricks-sql-connector
                      databricks-cli
                      papermill
                      #comment-parser
                      # pysail
                      #unfree
                      #databricks-connect
                      # airflow

                      wheel # for building pip packages
                      jupyter
                      jupyterlab
                      boto3
                      mrjob
                      requests
                      llm
                      py4j
                      #deltaspark
                      spark
                      findspark
                      netdata-pandas
                      deltalake
                      duckdb
                      awswrangler
                      pandas
                      gdown
                      dask
                      streamlit
                      #llm-ls
                      #jupyterlab-widgets
                      #widgetsnbextension
                      ipykernel
                      pipx
                      streamlit
                      ibis
                      torch
                      matplotlib
                      seaborn
                      #ibis-framework
                      #(nixpkgs_2305.python310.withPackages (ps: [ ps.torch ]))
                      #vllm
                      deltalake
                      pylint
                      pyspark
                      snowflake-connector-python
                      #TODO
                      # (ps.buildPythonPackage rec {
                      #   pname = "delta-spark";
                      #   version = "YOUR_DESIRED_VERSION";
                      #   src = pkgs.fetchPypi {
                      #     inherit pname version;
                      #     sha256 = "REPLACE_WITH_UPSTREAM_SHA256";

                      #   };
                      #   propagatedBuildInputs = [ ps.pyspark ];
                      #   doCheck = false;
                      # })
                    ]

                  ))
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
          jsShell = devenv.lib.mkShell {
            inherit inputs pkgs;
            modules = [
              ({ pkgs, ... }: {
                languages.ruby.enable = true;
                languages.javascript = {
                  package = pkgs.nodejs_20;
                  enable = true;
                  npm.install.enable = true;
                  corepack.enable = true;
                };

                packages = with pkgs; [
                  actionlint
                  alejandra
                  hugo
                  sass
                  sassc
                  imagemagick_light
                  trimage
                  #mkdocs
                  #reveal-md
                  #dart-saas
                  html-proofer
                  (ruby.withPackages (p: with p; [ listen sass sassc ]))
                  #awscli2
                ];
                # configure process, services and scripts from yblog/tools
                pre-commit = {
                  hooks = {
                    actionlint.enable = true;
                    alejandra.enable = true;
                    eslint.enable = true;
                    markdownlint = {
                      enable = true;
                      excludes = [ "node_modules" ];
                    };
                    prettier = {
                      enable = true;
                      excludes = [ "flake.lock" ];
                    };
                  };

                  settings.markdownlint.config = { MD013.code_blocks = false; };
                };

                enterShell = ''
                  export PATH="${pkgs.rubyPackages_3_4.sassc}/bin/sassc:${pkgs.rubyPackages_3_4.sass}/bin/sass:$PATH"
                '';
              })
            ];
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
                  hspec-expectations
                  hspec-formatter-github
                  hspec-need-env
                  #hspeck-setup
                  #hspeck-golden
                  # also available in nixpkgs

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
                  extensions
                  random
                  tasty-bench
                  tasty-discover
                  tasty
                  hspec
                  #stackage-cli
                  #hackage modules need be loeaded
                  hlint
                  #liquidhaskell-cabal
                ] ++ [
                  pkgs.zlib
                  pkgs.binutils
                  pkgs.gmp
                  pkgs.ncurses
                  pkgs.pkg-config
                  pkgs.ghciwatch
                  pkgs.libz
                  pkgs.ghcid
                  pkgs.hugo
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
              enterShell = ''
                export STACK_HOME=${pkgs.stack}/bin/stack
                export PKG_CONFIG_PATH="${pkgs.zlib}/lib/pkgconfig:${pkgs.gmp}/lib/pkgconfig:${pkgs.ncurses}/lib/pkgconfig";
                export C_INCLUDE_PATH="${pkgs.zlib}/include:${pkgs.gmp}/include:${pkgs.ncurses}/include";
                export  LIBRARY_PATH="${pkgs.zlib}/lib:${pkgs.gmp}/lib:${pkgs.ncurses}/lib:${pkgs.libz}/lib:$LIBRARY_PATH";

                 export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:${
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

          # programming envs for emacs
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

              enterTest = ''
                cargo test --all
              '';

              scripts.test-cli-integration.exec = ''
                # Build the CLI for integration tests
                cargo build --release
                export PATH="$PWD/target/release:$PATH"

                # Run CLI integration tests
                bash tests/cli-integration.sh
              '';

              processes = { backend.exec = "cargo watch -x run"; };
              # services.postgres = {
              #   enable = true;
              #   package = pkgs.postgresql_15;
              #   initialDatabases = [{ name = "rentirement"; }];
              #   extensions = extensions: [ ];
              # };
              env.NIX_LD = pkgs.lib.fileContents
                "${pkgs.stdenv.cc}/nix-support/dynamic-linker";

              packages = with pkgs; [ dbus cargo zsh zlib rust-script ];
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
    nixos-hardware = {
      url = "github:Nixos/nixos-hardware/master";
      #inputs.nixpkgs.follows = "nixos";
    };
    hercules-ci-agent.url = "github:hercules-ci/hercules-ci-agent/master";
    arion.url = "github:hercules-ci/arion";
    opsops = { url = "github:vst/opsops"; };
    #k3s

    nixidy = {
      url = "github:arnarg/nixidy";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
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
    gnvim = {
      url = "github:Gako358/neovim";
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
