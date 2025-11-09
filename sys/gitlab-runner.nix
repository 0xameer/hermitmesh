{ config, pkgs, lib, ... }: {
  virtualisation.docker.enable = true;
  age.secrets.authenticationTokenConfigFile =
    ./secrets/gitlab-runner/authentication-token.age;
  age.secrets.gitlabRunnerShellToken.file =
    ./secrets/gitlab-runner/shell-token.age;
  age.secrets.gitlabRunnerKubernetesToken.file =
    ./secrets/gitlab-runner/kubernetes-token.age;
  # not running yet
  # age.secrets.gitlabRunnerDockerToken.file =
  #   ./secrets/gitlab-runner-docker-token.age;

  services.gitlab-runner = {
    enable = true;
    concurrent = 12;
    services =
      let
        common-shell = {
          executor = "shell";
          environmentVariables = { SHELL = "${pkgs.zsh}/bin/zsh"; };
        };
        # common-docker = {
        #   executor = "docker";
        #   dockerImage = "nixpkgs/nix-flakes:nixos-24.05-x86_64-linux;
        #   registrationFlags = [ "--docker-network-mode host" ];
        #   environmentVariables = {
        #     https_proxy = "http://localhost:23080";
        #     http_proxy = "http://localhost:23080";
        #   };
        # };
      in
      {
        # runner for building in docker via host's nix-daemon
        # nix store will be readable in runner, might be insecure
        gitlab-pm-shell = common-shell // {
          authenticationTokenConfigFile =
            config.age.secrets.gitlabRunnerShellToken.path;
        };

        #not registered yet
        # gitlab-pm-docker = common-docker // {
        #   authenticationTokenConfigFile =
        #     config.age.secrets.gitlabRunnerDockerToken.path;
        # };
        nix = with lib; {
          # File should contain at least these two variables:
          # `CI_SERVER_URL`
          # `REGISTRATION_TOKEN`
          # deprectaed
          # https://github.com/NixOS/nixpkgs/pull/321052
          #registrationConfigFile = toString ./.ci.env;
          # community managed, automatically updated nix image with flakes + commands pre-enabled
          dockerImage = "nixpkgs/nix-flakes:nixos-24.05-x86_64-linux";
          #"nixpkgs/nix-flakes:nixos-${config.system.nixos.release}-${pkgs.system}";
          dockerVolumes = [
            # i don' use nix.conf
            #       "${nix-conf}:/etc/nix/nix.conf:ro"
            "/nix:/nix:ro"
            "/run/current-system/sw:/run/current-system/sw:ro"
            "/nix/var/nix/daemon-socket:/nix/var/nix/daemon-socket:ro"
            "/etc/ssl/certs/ca-certificates.crt:/etc/ssl/certs/ca-certificates.crt:ro"
            "/var/run/docker.sock:/var/run/docker.sock"
          ];

          dockerDisableCache = true;
          dockerPrivileged = false;
          preBuildScript = pkgs.writeScript "setup-container" ''
            unset SSL_CERT_FILE; unset GIT_SSL_CAINFO; unset NIX_SSL_CERT_FILE;
          '';
          registrationFlags = [
            "--docker-allowed-pull-policies=if-not-present"
            "--docker-devices=/dev/kvm"
            "--docker-network-mode host"
            "--docker-privileged"
          ];
          #       registrationFlags = [
          #   "--cache-s3-server-address=s3.example.com"
          #   "--cache-s3-access-key=$(cat ${access_key.path})"
          #   "--cache-s3-secret-key=$(cat ${secret_key.path})"
          #   "--cache-s3-bucket-name=$(cat ${bucket_name.path})"
          #   "--cache-s3-bucket-location=us-east-1"
          #   "--cache-s3-authentication_type=access-key"
          #   "--cache-type=s3"
          #   "--cache-shared"
          # ];
          environmentVariables = {
            NIX_REMOTE = "daemon";
            # NOTE: we override the nix installation in the container because
            # it is linked to the original nix store from the container.
            # However this store, nor the dynamic libraries in it, can be found
            # because of the overlay mount. Also ensure the nix version is
            # synced to the system nix daemon.
            PATH = (pkgs.lib.strings.makeSearchPathOutput "bin" "bin"
              (with pkgs; [ gnugrep coreutils nix openssh gitleaks bash git ]))
            + "/run/current-system/sw/sbin:/run/current-system/sw/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin";
            # PATH =
            #   "/run/current-system/sw/sbin:/run/current-system/sw/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin";
            NIX_PATH =
              "nixpkgs=/nix/var/nix/profiles/per-user/root/channels/nixos";
          };

          tagList = [ "nix" ];
          authenticationTokenConfigFile =
            config.age.secrets.authenticationTokenConfigFile.path;
        };
      };
  };

  systemd.services.gitlab-runner.serviceConfig.Shell = "${pkgs.zsh}/bin/zsh";
  systemd.services.gitlab-runner.serviceConfig.DynamicUser = lib.mkForce false;
  systemd.services.gitlab-runner.serviceConfig.User = "gitlab-runner";
  systemd.services.gitlab-runner.serviceConfig.Group = "gitlab-runner";
  systemd.services.gitlab-runner.serviceConfig.ExecStart = lib.mkForce ''
    ${pkgs.gitlab-runner}/bin/gitlab-runner run --config ''${HOME}/.gitlab-runner/config.toml --listen-address "127.0.0.1:9252" --working-directory ''${HOME}'';

  users.users.gitlab-runner = {
    uid = config.ids.uids.gitlab-runner;
    #isNormalUser = true;
    home = "/var/lib/gitlab-runner";
    description = "Gitlab Runner";
    group = "gitlab-runner";
    extraGroups = [ "docker" ];
    createHome = true;
  };
  users.groups.gitlab-runner.gid = config.ids.gids.gitlab-runner;
  services.cron = {
    enable = true;
    systemCronJobs = [ "@hourly root ${pkgs.docker-gc}/bin/docker-gc" ];
  };

}
