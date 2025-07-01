{ config, pkgs, lib, ... }:
with lib;
let
  ciServerUrl = "https://gitlab.com/";
  nixRunnerAuthenticationTokenFile =
    "/root/.gitlab/authentication_token_nixrunner.txt";
  dockerRunnerAuthenticationTokenFile =
    "/root/.gitlab/authentication_token_dockerrunner.txt";
  shellRunnerAuthenticationTokenFile =
    "/root/.gitlab/authentication_token_shellrunner.txt";
  writeAuthenticationTokenConfigScript = authenticationTokenFile:
    pkgs.writeShellScript "gitlab-runner-registration" ''
      CI_SERVER_URL=${ciServerUrl}
      CI_SERVER_TOKEN=$(cat "${authenticationTokenFile}")
    '';

  nixRunnerAuthenticationTokenConfigScript =
    writeAuthenticationTokenConfigScript nixRunnerAuthenticationTokenFile;
  dockerRunnerAuthenticationTokenConfigScript =
    writeAuthenticationTokenConfigScript dockerRunnerAuthenticationTokenFile;
  shellRunnerAuthenticationTokenConfigScript =
    writeAuthenticationTokenConfigScript shellRunnerAuthenticationTokenFile;
in {
  services.gitlab-runner = {

    enable = true;

    settings.concurrent = 8;

    clear-docker-cache.enable = true;

    services = {
      # runner for building via nix in docker
      # execution happens inside the container
      # but the container has read-access to the host's nix store
      nix = {
        authenticationTokenConfigFile =
          nixRunnerAuthenticationTokenConfigScript;
        dockerImage = "alpine";
        dockerVolumes = [
          "/nix/store:/nix/store:ro"
          "/nix/var/nix/db:/nix/var/nix/db:ro"
          "/nix/var/nix/daemon-socket:/nix/var/nix/daemon-socket:ro"
        ];
        dockerDisableCache = true;
        preBuildScript = pkgs.writeScript "setup-container" ''
          mkdir -p -m 0755 /nix/var/log/nix/drvs
          mkdir -p -m 0755 /nix/var/nix/gcroots
          mkdir -p -m 0755 /nix/var/nix/profiles
          mkdir -p -m 0755 /nix/var/nix/temproots
          mkdir -p -m 0755 /nix/var/nix/userpool
          mkdir -p -m 1777 /nix/var/nix/gcroots/per-user
          mkdir -p -m 1777 /nix/var/nix/profiles/per-user
          mkdir -p -m 0755 /nix/var/nix/profiles/per-user/root
          mkdir -p -m 0700 "$HOME/.nix-defexpr"

          . ${pkgs.nix}/etc/profile.d/nix.sh

          # packages include nix with flakes
          ${pkgs.nix}/bin/nix-env -i ${
            concatStringsSep " " (with pkgs; [ nix cacert git openssh ])
          }

          # activate config flags for flakes
          mkdir -p /etc/nix
          echo "experimental-features = nix-command flakes ca-derivations" >> /etc/nix/nix.conf

          git config --global url.https://gitlab-ci-token:''${CI_JOB_TOKEN}@git.ins.jku.at/.insteadOf ssh://git@git.ins.jku.at/
          git config --global --add url.https://gitlab-ci-token:''${CI_JOB_TOKEN}@git.ins.jku.at/.insteadOf https://git.ins.jku.at/
        '';

        environmentVariables = {
          ENV = "/etc/profile";
          USER = "root";
          NIX_REMOTE = "daemon";
          PATH =
            "/nix/var/nix/profiles/default/bin:/nix/var/nix/profiles/default/sbin:/bin:/sbin:/usr/bin:/usr/sbin";
          NIX_SSL_CERT_FILE =
            "/nix/var/nix/profiles/default/etc/ssl/certs/ca-bundle.crt";
        };
        tagList = [ "nix-container-shell" ];
      };

      # runner for building docker images
      # can run any arbitrary docker images
      docker-images = {
        authenticationTokenConfigFile =
          dockerRunnerAuthenticationTokenConfigScript;
        dockerImage = "docker:stable";
        dockerVolumes = [ "/var/run/docker.sock:/var/run/docker.sock" ];
        tagList = [ "docker-images" ];
        runUntagged = true;
      };

      # runner for executing stuff on host system
      # make sure to add required packages (including git!)
      # to `environment.systemPackages`
      # exection happens on the host
      # should be access controlled and only run trusted commands
      shell = {
        authenticationTokenConfigFile =
          shellRunnerAuthenticationTokenConfigScript;
        executor = "shell";
        tagList = [ "nix-host-shell" ];
      };

    };
  };
}
