{ config, pkgs, ... }:

{
  services.minio = {
    enable = true;
    secretKey = config.age.secrets.minio-secret-key.path;
    rootCredentialsFile = "/media/minio-root-credentials";
    listenAddress = ":9002";
    accessKey = config.age.secrets.minio-access-key.path;
    configDir = "/media/minio/config/";
    #dataDir = "/media/minio/data/";
    certificatesDir = "/media/minio/certs";
  };
  users.groups.attic = {
    # Adjust the gid to your liking
    gid = 603;
  };
  # test
  # services.atticd.useFlakeCompatOverlay = false;
  services.atticd =
    let
      cloudfare-account-id =
        "$(${pkgs.coreutils}/bin/cat ${config.age.secrets.cloudfare-account-id.path})";
    in
    {
      enable = true;
      environmentFile = config.age.secrets.atticd-environment.path;
      settings = {
        listen = "127.0.0.1:8083";

        # allowed-hosts = [ "${fqdn}" ];
        # api-endpoint = "https://${fqdn}/";

        storage = {
          type = "s3";
          region = "auto";
          bucket = "attic-cache";
          endpoint = "https://${cloudfare-account-id}.r2.cloudflarestorage.com";
        };

        chunking = {
          nar-size-threshold = 64 * 1024; # 64 KiB
          min-size = 16 * 1024; # 16 KiB
          avg-size = 64 * 1024; # 64 KiB
          max-size = 256 * 1024; # 256 KiB
        };

        garbage-collection = {
          interval = "12 hours";
          default-retention-period = "2 weeks";
        };
      };
    };
}
