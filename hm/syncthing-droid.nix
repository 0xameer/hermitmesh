{ config, pkgs, ... }: {

  services.syncthing = {
    enable = true;
    user = "xameer";
    group = "users";
    overrideDevices = true;
    overrideFolders = true;
    key = "${config.sops.secrets."syncthing_keys/${hostName}".path}";
    cert = "${config.sops.secrets."syncthing_certs/${hostName}".path}";
    settings = {
      options.relaysEnabled = false;
      devices = {
        machine2 = {
          addresses = [ "tcp://address.for.machine2" ];
          id = "O73QLPW-machine2-id";
        };
        server.id = "secret-secret-secret...";
        miniserver.id = "secret-secret-secret...";
        workstation.id = "secret-secret-secret...";
      };
      folders = {
        mariabackup = {
          path = "/backup/mariabackup";
          type = "sendonly";
        };
        "dir1" = {
          path = "/home/secret/secret";
          devices = [ "workstation" ];
          ignorePerms = false;
        };
      };
    };
  };
}
