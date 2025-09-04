{ config, pkgs, ... }:

{
  services.spark = {
    enable = true;
    # Example options you might configure:

    # The Spark version/package to use (if available)
    package = pkgs.apacheSpark; # adjust package name/version if needed

    # Spark master settings
    master = {
      hostname = "spark.local"; # hostname or IP for the Spark master
      port = 7077; # default master port
      webUiPort = 8080; # Web UI port
    };

    # Spark worker settings
    worker = {
      cores = 4;
      memory = "8g";
      webUiPort = 8092;
    };

    # Additional environment variables or configs if supported
    extraConfig = ''
      # Any additional spark config lines can be added here
      spark.eventLog.enabled true
    '';
  };
}
