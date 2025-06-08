{ config, lib, pkgs, ... }:

{
  services.syncthing = {
    enable = true;
    dataDir = "/home/xameer";
    user = "xameer";
    openDefaultPorts = true;
    overrideDevices = true;
    overrideFolders = true;
    settings = { };
  };
}
