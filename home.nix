{ inputs, config, lib, pkgs, callPackage, ... }:
let
  name = [ "xameer" "carnotweat" ];
  # remote = ["git@github.com:carnotweat/*" "git@git.sr.ht:~carnotweat/*" "git@gitlab.com:xameer/*"];

in
{

  home.username = "xameer";
  home.homeDirectory = "/home/xameer";
  imports = [ ./hm inputs.sops-nix.homeManagerModules.sops ];
  home.sessionVariables = rec {
    SHELL = "zsh";
    EDITOR = "${pkgs.emacs-nox} -nw -a \\ \\";
    GIT_EDITOR = EDITOR;
    VISUAL = "${pkgs.emacs-nox} -cna \\ \\";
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
    age.keyFile = "/home/xameer/.config/sops/age/keys.txt";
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
  # set cursor size and dpi for 4k monitor
  xresources.properties = {
    #"Xcursor.size" = 16;
    #"Xft.dpi" = 172;
  };
  dconf = {
    enable = true;
    settings = {
      # "org/gnome/shell" = {
      #   disable-user-extensions = false;

      #   enabled-extensions = with pkgs.gnomeExtensions; [
      #     blur-my-shell.extensionUuid
      #     gsconnect.extensionUuid
      #   ];
      # };
      "org/gnome/desktop/interface".color-scheme = "prefer-dark";
    };
  };
  # FIXME
  # Packages that should be installed to the user profile. and installing them in modules doesn't make them accessible to the programs. FIX paths
  home.packages = with pkgs; [
    gitflow
    connect
    isync
    #ghc
    yamlfmt
    yamllint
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
    pylint
    schemamap
    nixos-firewall-tool
    #postgresql
    ngrok
    nix-store-gcs-proxy
    # broken
    #hasura-graphql-engine
    # end of section
    #ltex-ls
    #jdk23_headless
    harper
    #git-filter-repo
    # gnumake
    # pandoc
    # texlive.combine
    # { inherit (texlive) scheme-context; }
    ripgrep
    goreleaser
    coreutils-prefixed
    buildpack
    nixpkgs-fmt
    markdownlint-cli2
    wl-clipboard
    xclip
    marksman
    pre-commit
  ];
  manual.manpages.enable = false;
  programs.lazygit = {
    enable = true;

    settings = {
      git = {
        paging = {
          colorArg = "always";
          useConfig = true;
        };
      };
    };
  };

  programs.ssh = {
    enable = true;
    matchBlocks = {
      "*" = {
        extraOptions = {
          # ?
          #AddKeysToAgent = "yes";
          #UseKeychain = "yes";
          IdentitiesOnly = "yes";
        };
      };
    };
  };
  # services.gnome-keyring =
  #   {
  #     enable = true;
  #     components = [ ssh ];
  #   };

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
  systemd.user.services.clipboard-manager = {
    Unit = {
      Description = "Clipboard manager";
      After = "graphical-session-pre.target";
      PartOf = "graphical-session.target";
    };
    Service = {
      ExecStart =
        "${pkgs.wl-clipboard}/bin/wl-paste -t text --watch clipman store --no-persist --max-items=200 --histpath=~/.local/share/clipman-primary.json";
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
    acceleration = "cuda";
    #port = 84341;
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
  programs.thefuck = {
    enable = true;
    enableInstantMode = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
  };
  programs.go = {
    enable = true;
    goPath = "go";
    goBin = "go/bin";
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

  programs.bash = {
    enable = true;
    enableCompletion = true;
    bashrcExtra = ''
      export PATH="$PATH:$HOME/bin:$HOME/.local/bin:$HOME/go/bin"
        # Create ssh sockets directory with the following code:
        if [[ ! -d /tmp/ssh-sockets/ ]]; then
          mkdir -p /tmp/ssh-sockets
          chmod 700 /tmp/ssh-sockets
        fi

          # Put the line below in ~/.bashrc or ~/bash_profile:
      #
      #   eval "$(jump shell bash)"
      #
      # The following lines are autogenerated:

      # __jump_prompt_command() {
      #   local status=$?
      #   jump chdir && return $status
      # }

      # j() {
      #   local dir="$(jump cd "$@")"
      #   test -d "$dir"  && cd "$dir"
      # }

      # [[ "$PROMPT_COMMAND" =~ __jump_prompt_command ]] || {
      #   PROMPT_COMMAND="__jump_prompt_command;$PROMPT_COMMAND"
      # }

      # complete -o dirnames -C '__jump_hint' j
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
