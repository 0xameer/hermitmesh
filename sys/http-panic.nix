# authenticated-http-proxy-panic.nix
{ config, pkgs, ... }:
let squidPort = 38274;
in {
  services.squid =
    let
      pwFile = pkgs.writeTextFile {
        name = "htpasswd";
        # 0xameer:hunter2
        #chane this pwd
        text = ''
          0xameer:$apr1$ho3nk3Ew$oi2o/GX1RCoBmb7TV4Tto.
        '';
      };
    in
    {
      enable = true;
      proxyPort = squidPort;
      extraConfig = ''
        dns_nameservers 8.8.8.8

        auth_param basic program ${pkgs.squid}/libexec/basic_ncsa_auth ${pwFile}
        auth_param basic realm proxy
        acl authenticated proxy_auth REQUIRED
        http_access allow authenticated
      '';
    };

  #Tor

  services.tor = {
    enable = true;
    client = {
      enable = true;
      privoxy.enable = true;
    };
    tsocks.enable = true;

  };
  services.privoxy.enable = true;
  services.privoxy.listenAddress = "0.0.0.0:8118";
  services.privoxy.extraConfig = ''
    forward-socks5 / 0.0.0.0:1080 .
  '';

  #Privoxy

  systemd.services.tailscaled.serviceConfig.EnvironmentFile =
    pkgs.writeTextFile {
      name = "tailscale-proxy.env";
      text = ''
        http_proxy=http://0xameer:hunter2@127.0.0.1:${toString squidPort}
        https_proxy=http://0xameer:hunter2@127.0.0.1:${toString squidPort}
        HTTP_PROXY=http://0xameer:hunter2@127.0.0.1:${toString squidPort}
        HTTPS_PROXY=http://0xameer:hunter2@127.0.0.1:${toString squidPort}
      '';
    };
}
