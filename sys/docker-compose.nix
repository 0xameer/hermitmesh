# Auto-generated using compose2nix v0.3.2-pre.
{ pkgs, lib, config, ... }:

{
  # Runtime
  virtualisation.podman = {
    enable = true;
    autoPrune.enable = true;
    dockerCompat = true;
    defaultNetwork.settings = { dns_enabled = true; };
    dockerSocket.enable = true;
    extraPackages = [
      #
    ];
  };

  # Enable container name DNS for all Podman networks.
  networking.firewall.interfaces = let
    matchAll =
      if !config.networking.nftables.enable then "podman+" else "podman*";
  in { "${matchAll}".allowedUDPPorts = [ 53 ]; };

  virtualisation.oci-containers.backend = "podman";

  # Containers
  virtualisation.oci-containers.containers."data" = {
    image = "postgres";
    environment = {
      "POSTGRES_DB" = "data_db";
      "POSTGRES_PASSWORD" = "data_password";
      "POSTGRES_USER" = "data_user";
    };
    volumes = [ "hasura-hraphql_db_data:/var/lib/postgresql/data:rw" ];
    ports = [ "5432:5432/tcp" ];
    log-driver = "journald";
    extraOptions =
      [ "--network-alias=data" "--network=hasura-hraphql_default" ];
  };
  systemd.services."podman-data" = {
    serviceConfig = { Restart = lib.mkOverride 90 "always"; };
    after = [
      "podman-network-hasura-hraphql_default.service"
      "podman-volume-hasura-hraphql_db_data.service"
    ];
    requires = [
      "podman-network-hasura-hraphql_default.service"
      "podman-volume-hasura-hraphql_db_data.service"
    ];
    partOf = [ "podman-compose-hasura-hraphql-root.target" ];
    wantedBy = [ "podman-compose-hasura-hraphql-root.target" ];
  };
  virtualisation.oci-containers.containers."hasura-hraphql-graphql-engine" = {
    image = "hasura/graphql-engine";
    environment = {
      "HASURA_GRAPHQL_DEV_MODE" = "true";
      "HASURA_GRAPHQL_ENABLED_LOG_TYPES" =
        "startup, http-log, webhook-log, websocket-log, query-log";
      "HASURA_GRAPHQL_ENABLE_CONSOLE" = "true";
      "HASURA_GRAPHQL_METADATA_DATABASE_URL" =
        "postgresql://meta_user:meta_password@meta:5432/meta_db";
      "PG_DATABASE_URL" =
        "postgresql://data_user:data_password@data:5432/data_db";
    };
    ports = [ "8080:8080/tcp" ];
    dependsOn = [ "data" "meta" ];
    log-driver = "journald";
    extraOptions =
      [ "--network-alias=graphql-engine" "--network=hasura-hraphql_default" ];
  };
  # postgres

  services.postgresql = {
    enable = true;
    #package = pkgs.postgresql_15;
    enableTCPIP = true;
    ensureDatabases = [ "data_db" ];
    # first create certfile server.crt
    settings = { ssl = false; };
    #default
    # port = 5432;
    identMap = ''
      # ArbitraryMapName systemUser DBUser
         superuser_map      root      postgres
         superuser_map      postgres  postgres
         # Let other names login as themselves
         superuser_map      /^(.*)$   \1
    '';
    authentication = pkgs.lib.mkOverride 10 ''
      #...
      #type database DBuser origin-address auth-method
      local all       all     trust
      # ipv4
      host  all      all     127.0.0.1/32   trust
      # ipv6
      host all       all     ::1/128        trust
    '';
    initialScript = pkgs.writeText "backend-initScript" ''
      CREATE ROLE nixcloud WITH LOGIN PASSWORD 'data_password' CREATEDB;
      CREATE DATABASE nixcloud;
      GRANT ALL PRIVILEGES ON DATABASE nixcloud TO nixcloud;
    '';
  };
  systemd.services."podman-hasura-hraphql-graphql-engine" = {
    serviceConfig = { Restart = lib.mkOverride 90 "always"; };
    after = [ "podman-network-hasura-hraphql_default.service" ];
    requires = [ "podman-network-hasura-hraphql_default.service" ];
    partOf = [ "podman-compose-hasura-hraphql-root.target" ];
    wantedBy = [ "podman-compose-hasura-hraphql-root.target" ];
  };
  virtualisation.oci-containers.containers."meta" = {
    image = "postgres";
    environment = {
      "POSTGRES_DB" = "meta_db";
      "POSTGRES_PASSWORD" = "meta_password";
      "POSTGRES_USER" = "meta_user";
    };
    volumes = [ "hasura-hraphql_db_meta:/var/lib/postgresql/data:rw" ];
    log-driver = "journald";
    extraOptions =
      [ "--network-alias=meta" "--network=hasura-hraphql_default" ];
  };
  systemd.services."podman-meta" = {
    serviceConfig = { Restart = lib.mkOverride 90 "always"; };
    after = [
      "podman-network-hasura-hraphql_default.service"
      "podman-volume-hasura-hraphql_db_meta.service"
    ];
    requires = [
      "podman-network-hasura-hraphql_default.service"
      "podman-volume-hasura-hraphql_db_meta.service"
    ];
    partOf = [ "podman-compose-hasura-hraphql-root.target" ];
    wantedBy = [ "podman-compose-hasura-hraphql-root.target" ];
  };

  # Networks
  systemd.services."podman-network-hasura-hraphql_default" = {
    path = [ pkgs.podman ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStop = "podman network rm -f hasura-hraphql_default";
    };
    script = ''
      podman network inspect hasura-hraphql_default || podman network create hasura-hraphql_default
    '';
    partOf = [ "podman-compose-hasura-hraphql-root.target" ];
    wantedBy = [ "podman-compose-hasura-hraphql-root.target" ];
  };

  # Volumes
  systemd.services."podman-volume-hasura-hraphql_db_data" = {
    path = [ pkgs.podman ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      podman volume inspect hasura-hraphql_db_data || podman volume create hasura-hraphql_db_data
    '';
    partOf = [ "podman-compose-hasura-hraphql-root.target" ];
    wantedBy = [ "podman-compose-hasura-hraphql-root.target" ];
  };
  systemd.services."podman-volume-hasura-hraphql_db_meta" = {
    path = [ pkgs.podman ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      podman volume inspect hasura-hraphql_db_meta || podman volume create hasura-hraphql_db_meta
    '';
    partOf = [ "podman-compose-hasura-hraphql-root.target" ];
    wantedBy = [ "podman-compose-hasura-hraphql-root.target" ];
  };

  # Root service
  # When started, this will automatically create all resources and start
  # the containers. When stopped, this will teardown all resources.
  systemd.targets."podman-compose-hasura-hraphql-root" = {
    unitConfig = { Description = "Root target generated by compose2nix."; };
    wantedBy = [ "multi-user.target" ];
  };
}
