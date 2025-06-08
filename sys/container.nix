# it can also run postgres
# ```
# having Database (or any other high load service) in a containers gives you following advantages:

# Scaling (containers can easily be spread among nodes with container orchestration tools like k8s)
# Easy deploy (all dependencies are inside)
# Easy upgrade (just replace the container)
# Easy testing (no need for db-cleaning procedures in advance of running tests) and others
# for prod bare metal is little better performance
# ```
{ config, pkgs, lib, ... }: {
  containers.hello-world = {
    autoStart = true;
    ephemeral = true;
    bindMounts = {
      "/mnt/config" = {
        hostPath = "/mnt/config";
        isReadOnly = false;
      };
    };
    hostBridge = "br0"; # Use a bridge on your system
    localAddress =
      "192.168.1.10/24"; # Configuring a static IP For the container
    privateNetwork = true;
    extraFlags = [
      # These extra flags are required for docker usage
      "--system-call-filter=keyctl"
      "--system-call-filter=bpf"
    ];
    config = { config, pkgs, lib, ... }: {
      system.stateVersion = "23.11";
      networking = {
        defaultGateway = "192.168.1.1";
        nameservers = [ "192.168.1.1" "1.1.1.1" ];
        nftables.enable = true; # Open firewall as needed
        firewall.allowedTCPPorts = [ 12345 54321 ];
        firewall.allowedUDPPorts = [ 12345 54321 ];
      };
      virtualisation.oci-containers = {
        backend =
          "docker"; # As of 23.11 Podman causes long container shutdown times, docker is quick.
        containers.hello-world = {
          image = "hello-world";
          extraOptions = [ "--net=host" ]; # Let docker have the whole host NIC
        };
      };
    };
  };
}
