{ config, lib, pkgs, ... }:

{
  services = {
    syncthing = {
      enable = true;
      user = "xameer";
      #dataDir = "/mnt/data"; # or the folder to which usb is mounted
      configDir =
        "/home/xameer/.config/syncthing"; # Folder for Syncthing's settings and keys. Will be overwritten by Nix!
      key = "/home/xameer/.keys/workstation/key.pem";
      cert = "/home/xameer/.keys/workstation/cert.pem";
      settings = {
        devices = {
          # Existing devices here!
          # pixel.name = "pixel";
          # pixel.id = "YOUR-LONG-DEVICE-ID-GOES-HERE";
        };
        folders = {
          syncthing-demo = {
            path = "/home/xameer/syncthing-demo";
            versioning = {
              type = "simple";
              params = {
                keep = "10";
                cleanoutDays = "0";
              };
            };
            # devices = ["pixel"];
          };
        };
      };
    };
  };
}
