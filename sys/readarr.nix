{ config, pkgs, ... }:

{
  services.readarr.enable = true;
  services.readarr.settings = {
    port = 8787;
    dataDir = "/var/lib/readarr";
    user = "readarr";
    group = "readarr";
  };
}
