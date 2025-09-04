# #########
#test
##########
{ config, lib, pkgs, ... }: {
  services.postgresql = {
    enable = true;
    #extensions = (p: [ p.pgvector p.lantern p.pg_graphql ]);
    #extensions = (pkgs.postgresql.withPackages (ps: with ps; [ pgvector ]));
    extensions = with pkgs.postgresql14Packages; [ lantern plpython3 ];
    #package = pkgs.postgresql_16;
    # default

    #"/srv/storage/postgresql/${config.services.postgresql.package.psqlSchema}";
    #
    #     ;

    ensureDatabases = [ "data_db" "meta_db" ];
    # let postgres alone be able to create roles ,
    # create dbs, and create roles/users here
    ensureUsers = [{
      name = "postgres";
      ensureClauses = {
        superuser = true;
        login = true; # not implied by superuser
        createrole = true;
        createdb = true;
        replication = true;
      };
    }
      # requires modularisation out of time for that
      # {
      #   name = data_user;
      #   ensureDBOwnership = true;
      #   ensureClauses = {
      #     #superuser = true;
      #     login = true; # not implied by superuser
      #     createrole = false;
      #     createdb = true;
      #     replication = true;
      #   };
      # }
      # {
      #   name = root;
      #   ensureDBOwnership = true;
      #   ensureClauses = {
      #     superuser = true;
      #     login = true; # not implied by superuser
      #     createrole = false;
      #     createdb = true;
      #     replication = true;
      #   };
      # }
    ];
    checkConfig = true;
    enableTCPIP = true;

    #default
    # port = 5432;
    #pg_hba.conf
    #      CREATE ROLE root WITH LOGIN CREATEDB SUPERUSER;
    #  CREATE USER data_user WITH LOGIN PASSWORD 'data_password' CREATEDB SUPERUSER;
    # root to connect as another user (e.g., postgres)
    # t socket-based authentication for Postgres vs user/password authentication.
    # be what may, I won't put root password in script
    identMap = ''
      # ArbitraryMapName systemUser DBUser
         superuser_map      root      postgres
         superuser_map      postgres  postgres
         # Let other names login as themselves
         superuser_map      /^(.*)$   \1
    '';
    authentication = pkgs.lib.mkForce ''
      # TYPE  DATABASE        USER            ADDRESS                 METHOD
      local   all             all                                     trust
      host    all             all             127.0.0.1/32            trust
      host    all             all             ::1/128                 trust
    '';
    initialScript = pkgs.writeText "backend-initScript" ''
      CREATE DATABASE "data_db" WITH OWNER "postgres" ENCODING 'UTF8' TEMPLATE template0;
      CREATE DATABASE "meta_db" WITH OWNER "postgres" ENCODING 'UTF8' TEMPLATE template0;
      GRANT ALL PRIVILEGES ON DATABASE data_db TO postgres;
      GRANT ALL PRIVILEGES ON DATABASE meta_db TO postgres;
      CREATE ROLE data_user WITH LOGIN PASSWORD 'data_password' CREATEDB;
      GRANT ALL PRIVILEGES ON DATABASE postgres TO postgres;
    '';
    settings = {
      ssl = false;
      log_statement = "all";
      log_line_prefix = pkgs.lib.mkForce "[%p] %a %u";
      #DBHOST = "/run/postgresql";
      listen_addresses = pkgs.lib.mkForce "*";
      # Connectivity;
      max_connections = 100;
      superuser_reserved_connections = 3;

      # Memory Settings;
      shared_buffers = "1024 MB";
      work_mem = "32 MB";
      maintenance_work_mem = "320 MB";
      effective_cache_size = "3 GB";
      effective_io_concurrency =
        100; # concurrent IO only really activated if OS supports posix_fadvise function;
      random_page_cost =
        1.25; # speed of random disk access relative to sequential access (1.0);
      synchronous_commit = "on";

      # Parallel queries: ;
      max_worker_processes = 3;
      max_parallel_workers_per_gather = 2;
      max_parallel_maintenance_workers = 2;
      max_parallel_workers = 3;
      parallel_leader_participation = "on";

      # Advanced features ;
      enable_partitionwise_join = "on";
      enable_partitionwise_aggregate = "on";
    };
  };
}
