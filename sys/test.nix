{}: {
  containers.sshtest = {
    autoStart = true;
    privateNetwork = true;
    hostAddress = "192.168.20.10";
    localAddress = "192.168.20.11";
    forwardPorts = [{
      protocol = "tcp";
      hostPort = 25;
      containerPort = 22;
    }];
    config = { config, pkgs, ... }: { services.openssh.enable = true; };
  };

  networking = {
    nat.enable = true;
    nat.internalInterfaces = [ "ve-+" ];
    nat.externalInterface = "enp7s0";
    nat.extraCommands =
      "iptables -t nat -A nixos-nat-post -d [CONTAINER-LOCAL-ADDRESS] -p tcp --dport [PORT] -j SNAT --to-source [CONTAINER-HOSTADDRESS]";
    firewall.enable = false;
  };
}
