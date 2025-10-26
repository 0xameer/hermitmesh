{ config, lib, pkgs, nixgl, ... }: {
  hardware.opengl = {
    enable = true;
    # try with nixgl
    package = config.lib.nixGL.wrap pkgs.mesa;
    # includes software rendering drivers like swrast
    extraPackages = with pkgs; [ libvdpau-va-gl ];

  };
}
