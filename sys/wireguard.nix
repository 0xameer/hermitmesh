{ config, pkgs, ... }:

let
  wgPrivateKey =
    "/hoem/xameer/clone/wg-privatekey"; # Adjust with your private key file
in
{
  networking = {
    wireguard = {
      enable = true;

      interfaces = {
        wg0 = {
          privateKeyFile = wgPrivateKey;
          addresses = [ "10.200.200.1/24" ]; # WireGuard subnet

          # Peers droid
          peers = [{
            publicKey = "<android-public-key>";
            allowedIPs = [ "10.200.200.2/32" ]; # Android's VPN IP
            endpoint = "<android-ip-or-dns>:51820";
            persistentKeepalive = 25;
          }];

          # PostUp and PostDown to integrate wg0 into your firewall/nftables and routing
          # Adapt to your nftables and routing specifics
          postUp = ''
            ip link set wg0 up
            ip addr add 10.200.200.1/24 dev wg0
            ip link set wg0 master br0
            # Your nftables commands to allow wg0 traffic, if needed
          '';
          postDown = ''
            ip link set wg0 down
            # Clean up nftables rules if necessary
          '';
        };
      };
    };

    # Your bridge and tap interfaces defined declaratively, example:
    bridges = {
      br0 = { interfaces = [ "tapbanking" "tapshopping" "wg0" ]; };
      br1 = { interfaces = [ "tapuntrusted" ]; };
      br2 = { interfaces = [ "tapdev" "tapcom" ]; };
    };
    interfaces.tapbanking.ipv4.addresses = [
      # your subnet here
    ];
    interfaces.tapshopping.ipv4.addresses = [
      # your subnet here
    ];
    interfaces.tapuntrusted.ipv4.addresses = [
      # your subnet here
    ];
    interfaces.tapdev.ipv4.addresses = [
      # your subnet here
    ];
    interfaces.tapcom.ipv4.addresses = [
      # your subnet here
    ];

  };

  # Your nftables ruleset goes into networking.nftables.ruleset (or extraRules)

}
