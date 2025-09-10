{ config, lib, pkgs, ... }: {
  programs.yt-dlp = {
    enable = true;
    settings = {
      embed-chapters = true; # embed all the things
      embed-metadata = true;
      embed-thumbnail = true;
      convert-thumbnail = "jpg";
      # so every file manager can show the thumbnail - webp support is not quite universal
      embed-subs = true;
      sub-langs = "all";
      # subtitle files are very small,
      # and sometimes language names are declared badly,
      # so worth it to grab them all
      downloader = "aria2c";
      downloader-args = "aria2c:'-c -x16 -s16 -k2M'";
      # -c is resume if interrupted ("continue"),
      # -x is max connections to a server,
      # -s is number of connections used for download of a specific file,
      # -k is size of chunks
      download-archive = "yt-dlp-archive.txt";
      # writes a file to the current directory specifying which files have already been downloaded -
      # nice for updating your collection of a channel's videos
      # (just run the download command again and it will grab only what you're missing)
      restrict-filenames = true; # disallow spaces, weird characters, etc.
      output =
        "%(upload_date>%Y-%m-%d)s--%(uploader)s--%(title)s--%(id)s.%(ext)s";
      # I like to be able to sort by date
      # and have enough info in the filename
      # so I don't need to open it to find out what it is,
      # so I include the:
      # - ISO 8601-style date
      # - uploader's name
      # - title of the video
      # - video ID (for easy copy pasta if I ever want to find it online,
      # e.g. to see the comment section or show notes.)
    };
  };
  programs.aria2 = {
    enable = true;
    settings = {
      listen-port = 60000;
      dht-listen-port = 60000;
      seed-ratio = 1.0;
      max-upload-limit = "50K";
      ftp-pasv = true;
    };

  };
}
