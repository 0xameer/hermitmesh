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
    , pre-commit-hooks, rycee-nurpkgs, nixpkgs-unstable, devshell, devenv, ...
    }:
    let
      system = "x86_64-linux";
      forAllSystems = nixpkgs.lib.genAttrs nixpkgs.lib.platforms.unix;
      overlays = [
        emacs-overlay.overlays.default
        # (final: prev: {
        #   emacs30 = prev.emacsGit.overrideAttrs (old: {
        #     name = "emacs30";
        #     src = emacs30-src;
        #     version = emacs30-src.shortRev;
        #     withImageMagick = true;
        #     withToolkitScrollBars = false;
        #     withWebP = true;
        #     withXwidgets = true;
        #   });
        # })
        #(final: prev: { inherit (nur.repos) instantos; })
      ];

      nixpkgsFor = forAllSystems (system:
        import nixpkgs {
          inherit system;
          #overlays = overlays;
        });
    in {

      nixosConfigurations = {
        # TODO please change the hostname to your own
        thinkpad = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./configuration.nix

            # make home-manager as a module of nixos
            # so that home-manager configuration will be deployed automatically when executing `nixos-rebuild switch`
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;

              # TODO replace ryan with your own username
              home-manager.users.xameer = import ./home.nix;

              # Optionally, use home-manager.extraSpecialArgs to pass arguments to home.nix
            }
          ];
        };

      };
      packages = forAllSystems (system: {

        ci = self.devShells.${system}.default.ci;
        devenv-up = self.devShells.${system}.default.config.procfileScript;
        devenv-test = self.devShells.${system}.default.config.test;
      });
      devShells = forAllSystems (system:
        let pkgs = nixpkgsFor.${system};
        in {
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
                markdownlint.enable = true;
                html-tidy.enable = true;
                actionlint.enable = false;
                hunspell.enable = true;
              };
            }];
          };
        });
    };
}
