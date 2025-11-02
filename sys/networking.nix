{ config, lib, pkgs, ... }: {
  networking.hostName = "thinkpad"; # Define your hostname.
  networking.wireless = { enable = false; };
  #fine 
  networking.networkmanager.enable = true;
  systemd.network.wait-online.enable = false;
  systemd.network.config.addRouteTablesToIPRoute2 = true;
  networking.iproute2 = {
    enable = true;
    # rttablesExtraConfig = ''
    #   1 wan_table
    #   2 vpn_table
    # '';
  };
  # nic bridges for vm vnet0, vnet1 works 
  networking = {
    nat = {
      enable = true;
      internalInterfaces = [ "vnet0" "vnet1" ]; # QEMU virtual NIC interfaces
      externalInterface = "wlp0s20f3"; # Host wireless interface
    };
    # interface nic nridge vnet0
    firewall = {
      enable = true;
      allowPing = true;
      trustedInterfaces = [ "tailscale0" ];
      allowedUDPPorts = [ config.services.tailscale.port 41641 ];
      allowedTCPPorts = [ config.services.tailscale.port ];

      interfaces."tailscale0".allowedTCPPorts = config.services.openssh.ports;

      extraCommands = ''
        iptables -A FORWARD -i vnet0 -o wlp0s20f3 -j ACCEPT
        iptables -A FORWARD -i wlp0s20f3 -o vnet0 -m state --state RELATED,ESTABLISHED -j ACCEPT
        iptables -t nat -A POSTROUTING -s 192.168.100.0/24 -o wlp0s20f3 -j MASQUERADE

        iptables -A FORWARD -i vnet1 -o wlp0s20f3 -j ACCEPT
        iptables -A FORWARD -i wlp0s20f3 -o vnet1 -m state --state RELATED,ESTABLISHED -j ACCEPT
        iptables -t nat -A POSTROUTING -s 192.168.101.0/24 -o wlp0s20f3 -j MASQUERADE
      '';

      extraStopCommands = ''
        iptables -D FORWARD -i vnet0 -o wlp0s20f3 -j ACCEPT || true
        iptables -D FORWARD -i wlp0s20f3 -o vnet0 -m state --state RELATED,ESTABLISHED -j ACCEPT || true
        iptables -t nat -D POSTROUTING -s 192.168.100.0/24 -o wlp0s20f3 -j MASQUERADE || true

        iptables -D FORWARD -i vnet1 -o wlp0s20f3 -j ACCEPT || true
        iptables -D FORWARD -i wlp0s20f3 -o vnet1 -m state --state RELATED,ESTABLISHED -j ACCEPT || true
        iptables -t nat -D POSTROUTING -s 192.168.101.0/24 -o wlp0s20f3 -j MASQUERADE || true
      '';
    };
  };

}
