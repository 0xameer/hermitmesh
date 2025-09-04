{ inputs, ... }: {
  imports = [ inputs.arion.nixosModules.arion ];

  age.secrets.netdata.file = ../secrets/netdata.age;

  virtualisation.arion = {
    backend = "docker";
    projects = {
      netdata.settings = {
        docker-compose.raw.networks.default.name = "netdata";

        services.netdata = {
          #
          service.image = "lloesche/netdata-server";
          #service.environment.env_file = "/run/agenix/netdata";
          service.volumes = [
            "/etc/silver_netdata/config:/config"
            "/etc/silver_netdata/data:/opt/netdata"
          ];
          service.ports = [ "2456-2457:2456-2457/udp" "9001:9001/tcp" ];
        };
      };

      netdata.settings = {
        docker-compose.raw.networks.default.name = "netdata";

        services.netdata = {
          service.image = "wolveix/netdata-server:latest";
          # setting these here as they arent special
          service.environment = {
            MAXPLAYERS = 4;
            PGID = 1000;
            PUID = 1000;
            STEAMBETA = "false";
          };

          service.volumes = [
            "/etc/silver_netdata/config:/config"
            "/etc/silver_netdata/datafiles:/config/datafiles"
          ];
          service.ports =
            [ "7777:7777/udp" "15000:15000/udp" "15777:15777/udp" ];
        };
      };

    };
  };

  services = {
    nginx.virtualHosts = {
      "valhiem.brendan.ie" = {
        forceSSL = true;
        useACMEHost = "brendan";

        locations."/".proxyPass = "http://localhost:2456";
      };
    };
  };
}
