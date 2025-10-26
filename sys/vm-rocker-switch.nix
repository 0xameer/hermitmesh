{ config, pkgs, system, ... }:

{
  #
  virtualisation.libvirtd.enable = true;
  # bridge initially contains only eth0. The bridge is effectively using eth0 as its port.
  #This does not mean the bridge is connected to docker0 or any other interface automatically.

  networking = {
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
        eth0.useDHCP = true;
        eth1.useDHCP = true;

        tapdev = mktap "10.0.2.2";
        tapcom = mktap "10.0.2.4";
        tapshopping = mktap "10.0.2.6";
        tapbanking = mktap "10.0.2.8";
        tapuntrusted = mktap "10.0.2.10";
      };
    nat = {
      enable = true;
      externalInterface = "eth1";
      internalIPs = [ "10.0.2.0/24" ];
    };
  };

}
