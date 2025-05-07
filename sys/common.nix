{ pkgs, ... }: {

  virtualisation = {
    oci-containers.backend = "podman";
    containers.enable = true;
    podman = { enable = true; };

    docker = {
      enable = true;
      autoPrune.enable = true;
      extraOptions = "--storage-driver overlay2";
    };
  };
  environment.systemPackages = with pkgs; [ docker-compose docker-client ];
}
