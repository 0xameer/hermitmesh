{ config, pkgs, ... }:

{
  imports = [ ./minio.nix ];
  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    recommendedTlsSettings = true;
    virtualHosts = {
      freshrss = {
        listen = [{
          addr = "127.0.0.1";
          port = 8087;
        }];
        serverName = "localhost";
      };
      # wasted 1/2 a day
      # "binarycache.xam" = {
      #   #extraConfig = host-config;
      #   locations."/" = {
      #     #proxyPass = "http://localhost:${9000}";
      #     extraConfig = ''
      #       allow 192.168.1.0/24;
      #       allow 127.0.0.1;
      #       deny all;
      #     '';
      #     #+ location-config;
      #   };
      # };

    };

  };

}
