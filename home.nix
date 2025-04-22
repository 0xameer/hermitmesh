{ config, pkgs, ... }:

{
  # TODO please change the username & home directory to your own
  home.username = "xameer";
  home.homeDirectory = "/home/xameer";

  # set cursor size and dpi for 4k monitor
  xresources.properties = {
    #"Xcursor.size" = 16;
    #"Xft.dpi" = 172;
  };

  # Packages that should be installed to the user profile.
  home.packages = with pkgs;
    [

    ];

  programs.git = {
    package = pkgs.gitAndTools.gitFull;
    enable = true;
    userName = "carnotweat";
    userEmail = "jasitis@gmail.com";
    #merge.conflictstyle = "diff3";
    #
    signing = {
      key = "C9290C2784FA98B480ABABB71FB20D8EE8067117";
      signByDefault = true;
    };
  };
  # starship - an customizable prompt for any shell
  programs.starship = {
    enable = true;
    # custom settings
    settings = {
      add_newline = false;
      aws.disabled = true;
      gcloud.disabled = true;
      line_break.disabled = true;
    };
  };
  systemd.user.services.emacs.Unit = {
    After = [ "graphical-session-pre.target" ];
    PartOf = [ "graphical-session.target" ];
  };
  #services.pass-secret-service.storePath =
  programs.browserpass = {
    enable = true;
    browsers = [ "firefox" "librewolf" ];
  };

  services.emacs = {
    enable = true;
    #package = pkgs.callPackage ./myEmacs.nix { };
    # Restart using `systemctl --user restart emacs`
    client.enable = true;
    #defaultEditor = true;
    socketActivation.enable = true;
    startWithUserSession = "graphical";
  };
  services.gpg-agent = {
    enable = true;
    defaultCacheTtl = 86400;
    defaultCacheTtlSsh = 86400;
    maxCacheTtl = 86400;
    maxCacheTtlSsh = 86400;
    enableSshSupport = true;
    extraConfig = ''
      pinentry-program ${pkgs.pinentry}/bin/pinentry-gnome3
      allow-emacs-pinentry
      allow-loopback-pinentry
    '';
  };
  services.ssh-agent.enable = true;
  programs.gpg = {
    enable = true;
    settings = {
      keyserver = "hkps://pgp.mit.edu";
      default-key = "C9290C2784FA98B480ABABB71FB20D8EE8067117";
    };

  };

  accounts.email = {
    accounts.gmail = {
      address = "jasitis@gmail.com";
      gpg = {
        key = "C9290C2784FA98B480ABABB71FB20D8EE8067117";
        signByDefault = true;
      };

      imap = {
        host = "imap.gmail.com";
        port = 993;
        tls = {
          enable = true;
          useStartTls = false;
        };
      };
      smtp = {
        host = "smtp.gmail.com";
        port = 587;
        tls = {
          enable = true;
          useStartTls = true;
        };
      };
      mbsync = {
        enable = true;
        create = "maildir";
      };
      msmtp.enable = true;
      notmuch.enable = true;
      primary = true;
      realName = "xameer";
      signature = {
        text = ''
          Send messages, not metadata
        '';
        showSignature = "append";
      };
      passwordCommand = "${pkgs.pass}/bin/pass show gmail/notmuch";
      # smtp = {
      #   host = "gmail.com";
      # };
      userName = "jasitis";
    };
  };
  programs.mbsync.enable = true;
  programs.msmtp.enable = true;
  programs.notmuch = {
    enable = true;
    hooks = { preNew = "mbsync --all"; };
  };
  programs.password-store = {
    enable = true;
    package = pkgs.pass.withExtensions (exts: [ exts.pass-otp ]);
  };
  programs.fd = { enable = true; };

  programs.direnv = {
    enable = true;
    config = {
      # redirected to /dev/null ?
      disable_stdin = false;
      stric_env = true;
      warn_timeout = "120s";
      hide_env_diff = false;
      # trusted dirs
      #[whitelist]
      #includes the envrc in subdirs too
      #prefix = ["/root/sysconf" "~/clone/deltanix"]
    };
    stdlib = "\n";
    # true by default
    #enableBashIntegration = true;
    nix-direnv.enable = true;
  };
  programs.emacs = { enable = true; };
  programs.zsh = { enable = true; };
  programs.bash = {
    enable = true;
    enableCompletion = true;
    bashrcExtra = ''
      export PATH="$PATH:$HOME/bin:$HOME/.local/bin:$HOME/go/bin"
    '';

    shellAliases = {
      #;
    };
  };

  # This value determines the home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update home Manager without changing this value. See
  # the home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "24.11";

  # Let home Manager install and manage itself.
  programs.home-manager.enable = true;
}
