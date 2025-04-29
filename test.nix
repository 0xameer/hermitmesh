{ config, pkgs, ... }:
let podman = pkgs.podman;
in {
  systemd.services.podman-create-pod = {
    serviceConfig.Type = "oneshot";
    wantedBy = [ "multi-user.target" ];
    script = ''
      ${podman}/bin/podman pod exists hasura-pg || \
        ${podman}/bin/podman pod create -n hasura-pg -p '127.0.0.1:8080:8080'

    '';
  };

  virtualisation = {
    podman = {
      enable = true;
      # dockerCompat = true;
    };
    oci-containers = { backend = "podman"; };
  };

  virtualisation.oci-containers.containers = {
    pg2 = {
      autoStart = true;
      image = "postgres:latest";
      # pod = "hasura-pod";
      # dependsOn = [ "podman-create-pod-postgres" ];
      environment = {
        POSTGRES_PASSWORD = "password";
        POSTGRES_USER = "postgres";
        POSTGRES_DB = "postgres";
      };
      volumes = [ "postgresql:/var/lib/postgresql/data" ];
    };
    hasura = {
      autoStart = true;
      image = "hasura/graphql-engine:latest";
      # pod = "hasura-pod";
      dependsOn = [ "pg2" ];
      ports = [ "8080:8080" ];
      environment = {
        HASURA_GRAPHQL_DATABASE_URL =
          "postgres://postgres:password@10.88.0.13:5432/postgres";
        HASURA_GRAPHQL_ENABLE_CONSOLE = "true";
      };
    };

  };

  users.groups.docker.members = [ "test" ];

  environment.systemPackages = with pkgs; [ docker-compose docker-client ];
}
