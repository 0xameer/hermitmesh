{
  description = "NixOS configuration";
  nixConfig = {
    extra-trusted-public-keys =
      "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=";
    extra-substituters = "https://devenv.cachix.org";
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-24.11";
    # home-manager, used for managing user configuration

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
      url = "github:nix-community/home-manager/release-24.11";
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
    devenv = {
      url = "github:cachix/devenv";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, home-manager, nur, emacs-overlay
    , pre-commit-hooks, nixgl, rycee-nurpkgs, nixpkgs-unstable, devshell, devenv
    , ... }:
    let
      system = "x86_64-linux";
      forAllSystems = nixpkgs.lib.genAttrs nixpkgs.lib.platforms.unix;
      unstable = import nixpkgs-unstable { inherit system; };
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
      nixpkgsFor = forAllSystems (system:
        import nixpkgs {
          inherit system;
          overlays = overlays;
        });
    in {
      nixosModules.base = { pkgs, ... }: {
        system.stateVersion = "22.05";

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
      nixosModules.vm = { ... }: {
        # Make VM output to the terminal instead of a separate window
        virtualisation.vmVariant.virtualisation.graphics = false;
      };

      nixosConfigurations = {
        linuxVM = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [ self.nixosModules.base self.nixosModules.vm ];
        };

        # one for container
        # nix build .#nixosConfigurations.machineIso.config.system.build.isoImage
        # rs-deploy for iso boot on remote host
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
            ({ pkgs, ... }: {
              # Enable SSH in the boot process.
              systemd.services.sshd.wantedBy =
                pkgs.lib.mkForce [ "multi-user.target" ];
              users.users.root.openssh.authorizedKeys.keys = [
                "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAKshqnmWvq+0PuQ//zV+AhYNUwu04OBfdacbAloe9GG xameer@disroot.org"
              ];
              isoImage.squashfsCompression = "gzip -Xcompression-level 1";
              networking = {
                usePredictableInterfaceNames = false;
                useDHCP = true;
                nameservers = [ "8.8.8.8" ];
              };
            })
          ];
        };

        # HOST
        thinkpad = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs system unstable rycee-nurpkgs; };
          modules = [
            ./configuration.nix

            # make home-manager as a module of nixos
            # so that home-manager configuration will be deployed automatically when executing `nixos-rebuild switch`
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;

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
        ci = self.devShells.${system}.default.ci;
        devenv-up = self.devShells.${system}.default.config.procfileScript;
        devenv-test = self.devShells.${system}.default.config.test;
      });
      devShells = forAllSystems (system:
        let pkgs = nixpkgsFor.${system};
        in {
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
          dot = pkgs.mkShellNoCC {
            buildInputs = with pkgs; [
              (writeScriptBin "dot-clean" ''
                nix-collect-garbage -d --delete-older-than 30d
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
                  sudo nixos-rebuild switch --flake .#
                fi
                if test $(uname -s) == "Darwin"; then
                  nix build "./#darwinConfigurations.$(hostname | cut -f1 -d'.').system"
                  ./result/sw/bin/darwin-rebuild switch --flake .
                fi
              '')

            ];
          };
          # devenv hooks for emacs

          default = devenv.lib.mkShell {
            inherit inputs pkgs;
            modules = [{
              pre-commit.hooks = {
                treefmt.enable = false;
                nixfmt-classic.enable = true;
                flake-checker.enable = false;
                markdownlint.enable = false;
                html-tidy.enable = true;
                actionlint.enable = false;
                hunspell.enable = false;
              };
            }];
          };
        });
    };
}
