{ inputs, unstable, config, lib, pkgs, callPackage, ... }:
let
  name = [ "xameer" "carnotweat" ];
  menu = "wofi -f -S run -i";
  modifier = "Mod4";
  # remote = ["git@github.com:carnotweat/*" "git@git.sr.ht:~carnotweat/*" "git@gitlab.com:xameer/*"];
  isGuest = config.services.qemuGuest.enable or false;
  myQemu = final: prev: {
  qemu = prev.qemu.overrideAttrs (o: {
    patches = o.patches ++ [ (prev.fetchpatch {
      name = "qemu-9p-performance-fix.patch";
      url = "https://gitlab.com/lheckemann/qemu/-/commit/ca8c4a95a320dba9854c3fd4159ff4f52613311f.patch";
      sha256 = "sha256-9jYpGmD28yJGZU4zlae9BL4uU3iukWdPWpSkgHHvOxI=";
    }) ];
  });
};
in
{

  home.username = "xameer";
  home.homeDirectory = "/home/xameer";
  imports = [
    ./hm
    inputs.sops-nix.homeManagerModules.sops
    #neovim-flake.nixosModules.hm
  ];
  home.sessionVariables = rec {
    SHELL = lib.mkForce "zsh";
    EDITOR = "${pkgs.emacs-nox}/bin/emacsclient -nw -a \\ \\";
    GIT_EDITOR = EDITOR;
    VISUAL = "${pkgs.emacs-nox}/bin/emacs-30.1 -cna \\ \\";
    QT_QPA_PLATFORM_PLUGIN_PATH = "${pkgs.qt6.qtbase.outPath}/lib/qt-6/plugins";
    XDG_SESSION_TYPE = "wayland";
    MOZ_ENABLE_WAYLAND = "1";
    #XDG_CURRENT_DESKTOP = "sway";
    # POSTGRES_USER = "postgres";
    # POSTGRES_PASSWORD = "postgres";
    # POSTGRES_HOST = "localhost";
    # POSTGRES_PORT = 5432;
    # PGUSER = POSTGRES_USER;
    # PGPASSWORD = POSTGRES_PASSWORD;
    # PGHOST = POSTGRES_HOST;
    # PGPORT = POSTGRES_PORT;
  };
  # secrets sops socket
  sops = {
    defaultSopsFile = /home/xameer/clone/dot/secrets.yaml;
    #age.keyFile = "/home/xameer/.config/sops/age/keys.txt";
    defaultSopsFormat = "yaml";
    defaultSymlinkPath = "/run/user/1000/secrets";
    defaultSecretsMountPoint = "/run/user/1000/secrets.d";
    secrets = {
      gitlab_runner_token = {
        # sopsFile = ./secrets.yml.enc; # optionally define per-secret files
        path = "${config.sops.defaultSymlinkPath}/gitlab_runner_token";
      };
    };
    age = {
      sshKeyPaths = [ "/home/xameer/.ssh/id_ed25519" ];
      keyFile = "/home/xameer/.config/sops/age/keys.txt";
      generateKey = true;
    };
  };
  xsession = {
    enable = true;
    #initExtra = extra + polybarOpts;
    #    windowManager.xmonad = {
    #   enable = true;
    #   enableContribAndExtras = true;
    #   extraPackages = hp: [
    #     hp.dbus
    #     hp.monad-logger
    #   ];
    #   config = ./config.hs;
    # };
    #command = "";
    # let
    #   xmonad = pkgs.xmonad-with-packages.override {
    #     packages = self: [ self.xmonad-contrib self.taffybar ];
    #   };
    # in
    # "${xmonad}/bin/xmonad";

  };
  # set cursor size and dpi for 4k monitor
  xresources.properties = {
    #"Xcursor.size" = 16;
    #"Xft.dpi" = 172;
  };
  gtk.font = {
    #name = "Noto Sans";
    size = "12";
  };
  home.pointerCursor = {
    gtk.enable = true;
    sway.enable = false;
    x11 = {
      enable = true;
      defaultCursor = "Adwaita";
    };
    package = pkgs.adwaita-icon-theme;
    name = "Adwaita";
    size = 22;
  };
  #home.keyboard.options
  # put in dataIO
  dconf = {
    enable = true;
    settings = {
      "org/gnome/desktop/session" = {
        idle-delay = 0; # Disable screen blanking timeout
      };
      "org/gnome/desktop/screensaver" = {
        lock-enabled = false; # Disable screen lock
        idle-activation-enabled = false; # Disable screensaver activation
      };
      "org/gnome/desktop/interface" = { show-battery-percentage = true; };
      "org/gnome/shell" = {

        #disable-user-extensions = false;
        disabled-extensions = [
          #
        ];
        enabled-extensions = with pkgs.gnomeExtensions; [
          appindicator.extensionUuid
          hide-universal-access.extensionUuid
          system-monitor.extensionUuid
        ];
      };
      "org/gnome/desktop/interface" = {
        clock-show-seconds = true;
        clock-show-weekday = true;
        color-scheme = "prefer-dark";
        enable-hot-corners = false;
        font-antialiasing = "grayscale";
        #font-hinting = "slight";
        gtk-theme = "Nordic";
        toolkit-accessibility = false;
      };
      #TODO wm keybingings & touchpad
      # "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" =
      #   {
      #     name = "kitty super";
      #     command = "kitty -e tmux";
      #     binding = "<Super>Return";
      #   };
      "org/gnome/shell/extensions/pop-shell" = {
        focus-right = "disabled";
        tile-by-default = true;
        tile-enter = "disabled";
      };
    };
  };
  # FIXME
  # Packages that should be installed to the user profile. and installing them in modules doesn't make them accessible to the programs. FIX paths
  home.packages = with pkgs; [
    gitflow
    wofi
    xorg.xinit
    unstable.qemu
    #python313Full
    xcftools
    gimp3-with-plugins
    (builtins.getFlake "github:yvan-sraka/cargo-cabal").defaultPackage.${system}
    # there re cooler bulkier alternatives
    # exported data, very cool though

    telegram-desktop
    nchat
    keybase-gui
    #gnomeExtensions.appindicator
    asciinema_3
    asciinema-automation
    argocd-autopilot
    hci
    mermaid-cli
    arion
    #nixhelm
    connect
    isync
    cachix
    # certs

    jicofo
    zoom-us
    teams-for-linux
    #teams
    # no default.nix in src repo
    #secretspec
    #ghc
    quickemu

    wireguard-tools
    certbot
    libgen-cli
    process-compose
    hasura-cli
    #k3s
    gotrue
    gotrue-supabase
    firebase-tools
    rover
    # although it shoud be available with devenv profile

    schemamap
    nixos-firewall-tool
    #postgresql
    ngrok
    nix-store-gcs-proxy
    # broken
    #hasura-graphql-engine
    # end of section
    #ltex-ls
    #jdk23_headle
    #git-filter-repo
    # gnumake
    # pandoc
    # texlive.combine
    # { inherit (texlive) scheme-context; }

    goreleaser
    coreutils-prefixed
    buildpack

    pre-commit
  ];
  manual.manpages.enable = false;
  programs.lsd = {
    enable = true;
    settings = {
      date = "relative";
      ignore-globs = [ ".git" ];
    };
    enableZshIntegration = true;
  };
  # services.dropbox = {
  #   enable = true;
  #   path = "${config.home.homeDirectory}/text/archive";
  # };
  #uses electon
  # programs.element-desktop = {
  #   enable = true;

  #   profiles = {
  #     laptop = {
  #       force_verification = false;
  #       brand = " Element ";
  #       disable_custom_urls = false;
  #       integrations_ui_url = " https://scalar.vector.im/ ";
  #       integrations_rest_url = " https://scalar.vector.im/api ";
  #     };
  #   };
  # };
  programs.lazygit = {
    enable = true;

    settings = {
      git = {
        paging = {
          colorArg = "\n      always ";
          useConfig = true;
        };
      };
    };
  };

  programs.ssh = {
    enable = true;
    controlMaster = "auto";
    # hostname of host machne for tailscale
    # exchnage between this and vm's localhost
    matchBlocks."thinkpad-1" = {
      hostname = "127.0.0.1";
      user = "xameer";
      port = 2222;
      identityFile = [ "~/.ssh/nixstore-id_ed25519" ];
      extraOptions = { IdentitiesOnly = "yes"; };
    };
    #key host multiplexing with hashknownhosts
    #     Whether the connection to the authentication agent (if any
    # will be forwarded to the remote machine.
    forwardAgent = false;
    extraConfig = ''
      IdentitiesOnly yes
    '';

  };
  services.trayscale = {
    enable = true;
    package = pkgs.trayscale;
    hideWindow = false;
  };
  # services.nextcloud-client = {
  #   enable = true;
  #   startInBackground = false;
  # };
  #Keybase
  # services.keybase.enable = true;
  # services.kbfs.enable = true;

  services.syncthing.enable = true;
  # systemd.user.services.dropbox = {
  #   #Unit = { Description = "Dropbox service"; };
  #   Install = { WantedBy = [ "default.target" ]; };
  #   Service = {
  #     #ExecStart = "${pkgs.dropbox}/bin/dropbox";
  #     Restart = "on-failure";
  #   };
  # };
  wayland.windowManager.sway = {
    enable = false;
    checkConfig = false;
    wrapperFeatures.gtk = true;
    #input."*".xkb_layout = "us";
    config = rec {
      gaps.inner = 10;
      gaps.outer = config.wayland.windowManager.sway.config.gaps.inner;
      modifier = "Mod4"; # Use only Mod4, no Shift or Alt combined
      keybindings = {
        "${modifier}+Return" = "exec kitty"; # open terminal
        "${modifier}+d" = "exec dmenu_run"; # open menu
        "${modifier}+b" = "swaybar"; # show swaybar
      };
      # modifier = "Mod4"; # Change from Shift to Mod4 (Super key)
      # keybindings = pkgs.lib.mkOptionDefault {
      #   "${modifier}+x" = "kill";
      #   "${modifier}+n" = "exec ${menu}";
      #   "${modifier}+C+f" = "exec firefox -p default";
      #   "${modifier}+c" = ''exec grim -g "$(slurp)" - | wl-copy'';
      #   "${modifier}+Shift+c" = ''
      #     exec mkdir -p /home/xameer/Pictures/$(date +%F)
      #     exec grim -g "$(slurp)" - | tee /home/xameer/Pictures/$(date +%F)/$(date +%H-%M-%S).png
      #   '';
      # };
      bars = [{ "command" = "waybar"; }];
      menu = "wofi --show run -i";
      # Use kitty as default terminal
      terminal = "kitty";
      startup = [
        # Launch Firefox on start
        { command = "firefox"; }
      ];
    };

    extraSessionCommands = "export LIBGL_ALWAYS_SOFTWARE=1";
  };
  # kanshi systemd service
  # systemd.user.services.kanshi = {
  #   #description = "kanshi daemon";
  #   environment = {
  #     WAYLAND_DISPLAY = "wayland-1";
  #     DISPLAY = ":0";
  #   };
  #   serviceConfig = {
  #     Type = "simple";
  #     ExecStart = "${pkgs.kanshi}/bin/kanshi -c kanshi_config_file";
  #   };
  # };

  #wayland.systemd.target = "sway-session.target";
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
  programs.pgcli = {
    enable = true;
    settings = {

      main = {
        smart_completion = true;
        vi = true;
      };

      "named queries".simple = "select * from abc where a is not Null";
    };
  };
  systemd.user.services.clipboard-manager = {
    Unit = {
      Description = "Clipboard manager";
      After = "graphical-session-pre.target";
      PartOf = "graphical-session.target";
    };
    Service = {
      ExecStart =
        "${pkgs.wl-clipboard}/bin/wl-paste -t text --watch clipman store --no-persist --max-items = 200 - -histpath=~/.local/share/clipman-primary.json";
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install = { WantedBy = [ "graphical-session.target" ]; };
  };

  systemd.user.services.emacs.Unit = {
    After = [ "graphical-session-pre.target" ];
    PartOf = [ "graphical-session.target" ];
  };
  services.ollama = {
    enable = true;
    host = "localhost";
    #acceleration = "cuda";
    #port = 84341;
  };
  services.mako = {
    enable = true;
    settings = {
      actions = true;
      anchor = "top-right";
      background-color = "#000000";
      border-color = "#FFFFFF";
      border-radius = 0;
      default-timeout = 0;
      font = "monospace 10";
      height = 100;
      width = 300;
      icons = true;
      ignore-timeout = false;
      layer = "top";
      margin = 10;
      markup = true;

      # Section example
      "actionable=true" = { anchor = "top-left"; };
    };
  };
  services.emacs = {
    enable = true;
    #package = pkgs.callPackage ./pkgs/emacs.nix { };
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
  # essentials
  programs.gpg = {
    enable = true;
    settings = {
      personal-cipher-preferences = "AES256 AES192 AES";
      personal-digest-preferences = "SHA512 SHA384 SHA256";
      personal-compress-preferences = "ZLIB BZIP2 ZIP Uncompressed";
      default-preference-list =
        "SHA512 SHA384 SHA256 AES256 AES192 AES ZLIB BZIP2 ZIP Uncompressed";
      cert-digest-algo = "SHA512";
      s2k-digest-algo = "SHA512";
      s2k-cipher-algo = "AES256";
      charset = "utf-8";
      fixed-list-mode = true;
      no-comments = true;
      no-emit-version = true;
      keyid-format = "0xlong";
      list-options = "show-uid-validity";
      verify-options = "show-uid-validity";
      with-fingerprint = true;
      require-cross-certification = true;
      no-symkey-cache = true;
      use-agent = true;
      throw-keyids = true;
      keyserver = "hkps://pgp.mit.edu";
      default-key = "C9290C2784FA98B480ABABB71FB20D8EE8067117";

    };

  };
  programs.mbsync = {
    enable = true;
    package = pkgs.isync;
    groups = {
      inboxes = {
        gmail = [ "Inbox" ];
        #disroot = [ "Inbox" ];
      };
    };
  };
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
      #evals but fails on runtime
      #cache-default = 4000000;
    };
  };
  programs.afew = {
    enable = true;
    extraConfig = ''
      [SpamFilter]
      [KillThreadsFilter]
      [ListMailsFilter]
      [ArchiveSentMailsFilter]
      [FolderNameFilter]
      maildir_separator = /

      [MailMover]
      folders = gmail/Inbox
      rename = true

      gmail/Inbox = 'NOT tag:Inbox':"gmail/[Gmail]/All Mail"
    '';
  };
  # eo essentials
  accounts.email = {
    # FIXME problmes with sendemail
    # accounts.disroot = {
    #   address = "xameer@disroot.org";
    #   gpg = {
    #     #key = "";
    #     signByDefault = true;
    #   };

    #   imap = {
    #     host = "disroot.org";
    #     port = 993;
    #     tls = {
    #       enable = true;
    #       useStartTls = false;
    #     };
    #   };
    #   smtp = {
    #     host = "disroot.org";
    #     port = 587;
    #     tls = {
    #       enable = true;
    #       useStartTls = true;
    #     };
    #   };
    #   realName = "xameer";
    #   signature = {
    #     text = ''
    #       Send messages, not metadata
    #     '';
    #     showSignature = "append";
    #   };
    # };
    # add sdf.org ac if needed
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
  services.mbsync.postExec = "${pkgs.notmuch}/bin/notmuch new";
  programs.notmuch = {
    enable = true;
    new.tags = [ "new" ];
    hooks.preNew = "mbsync --all";
    hooks.postNew = ''
      ${pkgs.afew}/bin/afew --tag --new
      ${pkgs.afew}/bin/afew --move-mails
    '';
  };

  # programs.notmuch = {
  #   enable = true;
  #   hooks = {preNew = "mbsync --all";  };
  # };
  # some utils.py breaks on gdm session
  programs.thefuck = {
    enable = false;
    enableInstantMode = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
  };
  programs.waybar = {
    enable = false;
    settings.main = { modules-right = [ "clock" ]; };
    # style = "";

  };
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        #font = userSettings.font + ":size=20";
        dpi-aware = "no";
        show-actions = "yes";
        terminal = "${pkgs.kitty}/bin/kitty";
      };
      colors.background = "ffffffff";
    };

  };
  programs.go = {
    enable = true;
    goPath = "go";
    #like ${pkgs.go}/bin or GO_HOME as ${pkgs.go}
    goBin = "{pkgs.go}/bin/go";
  };
  programs.k9s.enable = true;
  programs.jq = { enable = true; };
  programs.password-store = {
    enable = true;
    package = pkgs.pass.withExtensions (exts: [ exts.pass-otp ]);
    settings = {
      PASSWORD_STORE_DIR =
        "${config.home.homeDirectory}/.local/share/password-store";
    };
  };
  programs.fd = { enable = true; };

  programs.direnv = {
    enable = true;
    config = {
      # redirected to /dev/null ?
      #disable_stdin = false;
      stric_env = true;
      warn_timeout = "120s";
      #hide_env_diff = true;
      # trusted dirs
      #[whitelist]
      #includes the envrc in subdirs too
      #prefix = ["/root/sysconf" "~/clone/deltanix"]
    };
    nix-direnv.enable = true;
  };
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };
  programs.bash = {
    enable = true;
    enableCompletion = false;
    #package = [ pkgs.bashInteractive ];
    initExtra = lib.mkOrder 2000 ''
      eval "$(${lib.getExe pkgs.zoxide} init bash)"
    '';
    bashrcExtra = ''
      export PATH="$PATH:$HOME/bin:$HOME/.local/bin:$HOME/go/bin:$HOME/.cargo/bin"
        # Create ssh sockets directory with the following code:
        if [[ ! -d /tmp/ssh-sockets/ ]]; then
          mkdir -p /tmp/ssh-sockets
          chmod 700 /tmp/ssh-sockets
        fi
        export MAMBA_EXE='/nix/store/2ah0q17aw06rd8qddv4ismvgvq9hhk7w-micromamba-1.5.8/bin/micromamba';
        export MAMBA_ROOT_PREFIX='/home/xameer/micromamba';
        __mamba_setup="$("$MAMBA_EXE" shell hook --shell bash --root-prefix "$MAMBA_ROOT_PREFIX" 2> /dev/null)"
        if [ $? -eq 0 ]; then
        eval "$__mamba_setup"
        else
        alias micromamba="$MAMBA_EXE"  # Fallback on help from mamba activate
        fi
        unset __mamba_setup
    '';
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
