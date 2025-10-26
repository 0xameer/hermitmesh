{ config, pkgs, system, ... }:
let
  # Define sets of IPs (replace with real domain-resolved IPs for banking/shopping)
  bankingIPs = [ "192.168.10.0/24" "192.168.11.0/24" ];
  shoppingIPs = [ "192.168.20.0/24" "192.168.21.0/24" ];
  nftRules = ''
    flush ruleset

    table inet filter {
     set banking_ips {
        type ipv4_addr
        elements = { ${toString bankingIPs} }
      }
      set shopping_ips {
        type ipv4_addr
        elements = { ${toString shoppingIPs} }
      }

      chain input {
        type filter hook input priority 0; policy drop;

        # Loopback interface
        iifname "lo" accept

        # Allow established and related connections globally
        ct state { established, related } accept

        # Allow ICMP for ping globally
        ip protocol icmp accept
        ip6 nexthdr icmpv6 accept

        # Allow full traffic on trusted tailscale0 interface
        iifname "tailscale0" accept

        # Allow SSH on wg0 and tailscale0
        iifname "wg0" tcp dport 22 accept
        iifname "tailscale0" tcp dport 22 accept

        # Allow Tailscale UDP/TCP port (usually 41641)
        udp dport 41641 accept
        tcp dport 41641 accept

        # Bridge br0: banking and shopping taps
        # Allow HTTP/HTTPS, DNS, VPN
        iifname "br0" tcp dport { 80, 443 } accept
        iifname "br0" udp dport { 53, 51820, 1194, 500, 4500 } accept
        iifname "br0" tcp dport 53 accept
        iifname "br0" udp dport 53 accept
        # Allow established/related on br0
        ct state { established, related } accept

        # Bridge br1 (untrusted): allow only established/related
        iifname "br1" ct state { established, related } accept

        # Bridge br2 (mail and dev)
        iifname "br2" tcp dport 22 accept           # SSH
        iifname "br2" tcp dport { 25, 465, 587, 143, 993, 110, 995 } accept  # SMTP, IMAP, POP3
        iifname "br2" tcp dport { 80, 443, 53 } accept
        iifname "br2" udp dport { 53, 123, 51820, 1194, 500, 4500 } accept  # DNS, NTP, VPN
        # Allow established/related on br2
        ct state { established, related } accept
      }

      chain forward {
        type filter hook forward priority 0; policy drop;

        ct state { established, related } accept

        # Forward between WiFi and bridges
        iifname "wlp0s20f3" oifname { "br0", "br1", "br2" } accept
        iifname { "br0", "br1", "br2" } oifname "wlp0s20f3" accept

        # Internal forwarding within each bridge
        iifname "br0" oifname "br0" accept
        iifname "br1" oifname "br1" accept
        iifname "br2" oifname "br2" accept

        # No forwarding between bridges by default
      }
    }

    table inet mangle {
      chain prerouting {
        type filter hook prerouting priority 0; policy accept;

        # Mark packets by destination IP to banking or shopping IP sets
        ip daddr @banking_ips meta mark set 1
        ip daddr @shopping_ips meta mark set 2
      }
    }

    table ip nat {
      chain postrouting {
        type nat hook postrouting priority 100; policy accept;

        # Masquerade outbound on wireless interface
        oifname "wlp0s20f3" masquerade
      }
    }

  '';
in
{
  boot.kernelModules = [ "tun" "tap" "bridge" ];
  networking.bridges = {
    br0 = { interfaces = [ "tapbanking" "tapshopping" ]; };
    # isolation
    br1 = { interfaces = [ "untrusted" ]; };
    # mail and sysops
    br2 = { interfaces = [ "tapdev" "tapcom" ]; };
  };
  networking = {
    nftables = {
      enable = true;
      rules = nftRules;
      # Add routing rules for fwmark based routing
      # Note: You also need ip rule/route setup, here's a startup script example
      firewall.extraCommands = ''
        ${pkgs.nftables}/bin/nft -f - <<EOF
        # flush any previous rules
        ip rule flush priority 100
        # Create routing tables 101, 102 for banking and shopping
        echo "101 banking" >> /etc/iproute2/rt_tables
        echo "102 shopping" >> /etc/iproute2/rt_tables

        # Add routing rules for marked packets
        ip rule add fwmark 1 table banking priority 100
        ip rule add fwmark 2 table shopping priority 101

        # Add default routes per table through respective tap interfaces
        ip route add default dev tapbanking table banking
        ip route add default dev tapshopping table shopping
         EOF
      '';
    };

    networking.firewall.allowSsh = true;
    # networking.firewall.extraNftablesRules = ''
    #       table inet tapfilter {
    #     chain input {
    #       type filter hook input priority 0; policy accept;

    #       iifname "tapbanking" mark set 1
    #       iifname "tapshopping" mark set 2
    #       iifname "tapuntrusted" mark set 3
    #        # Allow all others by default
    #     }
    #   }
    #'';
    useDHCP = false;
    interfaces =
      let
        mktap = ip: {
          virtual = true;
          virtualOwner = "xameer";
          ipv4.addresses = [{
            address = ip;
            prefixLength = 24;
          }];
        };
      in
      {
        wlp0s20f3.useDHCP = true;
        # change upon connecting to jio routerq
        enp0s31f6.useDHCP = false;
        tapdev = mktap "10.96.108.2";
        tapcom = mktap "10.96.108.4";
        tapshopping = mktap "10.96.108.6";
        tapbanking = mktap "10.96.108.8";
        tapuntrusted = mktap "10.96.108.10";
      };
    nat = {
      enable = true;
      externalInterface = "eno2";
      internalIPs = [ "10.96.108.0/24" ];
    };
  };
  # policy routing for kernel
  systemd.services.setupRouting = {
    description = "Setup ip rule and route for nftables fwmark routing";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart =
        "${pkgs.bash}/bin/bash -c '${config.networking.firewell.extraCommands}'";
      RemainAfterExit = true;
    };
  };
  systemd.services.setupTunTapBridges = {
    description = "Setup TUN device, tap interfaces, and attach to bridges";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = ''
        /sbin/ip tuntap add dev mytun mode tun
        /sbin/ip link set mytun up

        /sbin/ip tuntap add dev tapbanking mode tap
        /sbin/ip link set tapbanking up

        /sbin/ip tuntap add dev tapshopping mode tap
        /sbin/ip link set tapshopping up

        /sbin/ip tuntap add dev tapuntrusted mode tap
        /sbin/ip link set tapuntrusted up

        /sbin/ip tuntap add dev tapdev mode tap
        /sbin/ip link set tapdev up

        /sbin/ip tuntap add dev tapcom mode tap
        /sbin/ip link set tapcom up

        # Create bridges if not exist and add interfaces
        /sbin/ip link add name br0 type bridge || true
        /sbin/ip link set dev tapbanking master br0
        /sbin/ip link set dev tapshopping master br0
        /sbin/ip link set br0 up

        /sbin/ip link add name br1 type bridge || true
        /sbin/ip link set dev tapuntrusted master br1
        /sbin/ip link set br1 up

        /sbin/ip link add name br2 type bridge || true
        /sbin/ip link set dev tapdev master br2
        /sbin/ip link set dev tapcom master br2
        /sbin/ip link set br2 up
      '';
    };
  };

  systemd.services.tapshopping-netdev.enable = true;
  systemd.services.tapuntrusted-netdev.enable = true;
  systemd.services.tapcom-netdev.enable = true;
  systemd.services.tapbanking-netdev.enable = true;
  systemd.services.tapdev-netdev.enable = true;
}
