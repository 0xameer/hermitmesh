{ config, pkgs, ... }: {
  services.tailscale = {
    permitCertUid = "xameer";
    enable = true;
    # full network access
    openFirewall = true;
    #authKeyFile = config.age.secrets.vpn-preauth.path;
    # extraUpFlags = [
    #   #"--login-server=https://your-instance" # if you use a non-default tailscale coordinator
    #   "--accept-dns=false" # if its' a server you prolly dont need magicdns
    #   "--stateful-filtering"
    #   "--accept-dns=false"
    #   #"--advertise-routes=10.0.0.0/24,10.0.50.0/24,10.0.51.0/24"
    # ];
    # Set the required sysctl's to use the server as a subnet router or
    # exit node
    useRoutingFeatures = "server";
  };
  # risky , double check
  # when I do the 2 below container fails, no it's something else
  services.openssh.openFirewall = false;
  # fileSystems."/var/lib/tailscale" = {
  #   device = "/nix/persist/var/lib/tailscale";
  #   fsType = "none";
  #   options = [ "bind" ];
  # };
  networking.firewall = {
    checkReversePath = "loose";
    trustedInterfaces = [ config.services.tailscale.interfaceName ];
    allowedUDPPorts = [ config.services.tailscale.port ];
  };
  #age.secrets.vpn-preauth.file = ../secrets/vpn-preauth.age;
}
