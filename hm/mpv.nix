{ inputs, unstable, lib, config, pkgs, system, nixgl, rycee-nurpkgs, }: {
  programs.mpv = {
    enable = true;
    package = (pkgs.mpv-unwrapped.wrapper {
      mpv = pkgs.mpv-unwrapped.override {
        #ffmpeg = pkgs.ffmpeg-full;
        waylandSupport = true;
      };
      scripts = with pkgs.mpvScripts; [ uosc sponsorblock ];

    });

    config = {
      hwdec = "auto-safe";
      vo = "gpu";
      profile = "gpu-hq";
      gpu-context = "wayland";
      #profile = "high-quality";
      ytdl-format = "bestvideo+bestaudio";
      cache-default = 4000000;
    };
  };
}
