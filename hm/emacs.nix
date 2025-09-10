{ config, unstable, nixgl, lib, pkgs, flake-inputs, system, ... }:
let
  emacsPkgs =
    let
      # an elisp lib which can be loaded with init.el

      custom-runtime-env-el =
        let
          tex = pkgs.texlive.combine { inherit (pkgs.texlive) scheme-context; };
          # for ld_library_path
        in
        pkgs.writeTextFile {
          name = "custom-runtime-env.el";
          text = ''
            (setq insert-directory-program "${pkgs.coreutils-prefixed}/bin/gls")
            (setenv "PATH" (concat (getenv "NIX_PATH")
                                   "${pkgs.pandoc}/bin:${pkgs.nixpkgs-fmt}/bin:${pkgs.jdk23_headless}/bin/java:${pkgs.bibtex2html}/bin"))

            (add-to-list 'exec-path "${pkgs.jdk23_headless}/bin")
            (add-to-list 'exec-path "${pkgs.stack}/bin")
            (add-to-list 'exec-path "${pkgs.ormolu}/bin")
             (add-to-list 'exec-path "${pkgs.pkg-config}/bin")
              (add-to-list 'exec-path "${pkgs.zlib}/bin")
            (add-to-list 'exec-path "${unstable.haskell.compiler.ghc984}/bin")
            (add-to-list 'exec-path "${pkgs.haskellPackages.haskell-language-server}/bin")
            (add-to-list 'exec-path "${pkgs.haskellPackages.pandoc-cli}/bin")
            (add-to-list 'exec-path "${pkgs.sqlite}/bin")
            (add-to-list 'exec-path "${pkgs.rust-analyzer}/bin")
            (add-to-list 'exec-path "${pkgs.python312Packages.jedi-language-server}/bin")
            (add-to-list 'exec-path "${pkgs.python312Packages.jedi}/bin")
            (add-to-list 'exec-path "${pkgs.python312Packages.epc}/bin")
            (add-to-list 'exec-path "${pkgs.python312Packages.python-lsp-server}/bin")
            (add-to-list 'exec-path "${pkgs.nixfmt}/bin")
            (add-to-list 'exec-path "${pkgs.nixpkgs-fmt}/bin")
            (add-to-list 'exec-path "${pkgs.libtool}/bin")
            (add-to-list 'exec-path "${pkgs.libvterm}/bin")
            (add-to-list 'exec-path "${pkgs.xclip}/bin")
            (add-to-list 'exec-path "${pkgs.wl-clipboard}/bin")
            (add-to-list 'exec-path "${pkgs.hledger}/bin")
            (add-to-list 'exec-path "${pkgs.wl-clipboard-x11}/bin")
            (add-to-list 'exec-path "${pkgs.universal-ctags}/bin")
            (add-to-list 'exec-path "${pkgs.global}/bin")
            (add-to-list 'exec-path "${pkgs.hugo}/bin")
            (add-to-list 'exec-path "${pkgs.gh}/bin")
            (add-to-list 'exec-path "${pkgs.jupyter}/bin")
          '';
        };

      custom-runtime-env = pkgs.stdenv.mkDerivation {
        name = "emacs-custom-runtime-env";
        phases = [ "installPhase" ];

        installPhase = ''
          mkdir -p $out/share/emacs/site-lisp
          cp ${custom-runtime-env-el} $out/share/emacs/site-lisp/custom-runtime-env.el
        '';
      };
    in
    epkgs:
    (with epkgs.melpaPackages; [
      pdf-tools
      lsp-metals
      lua-mode
      window-purpose
      aio
      telega
      meow-tree-sitter
      async
      aria2
      torrent-mode

      #window-purpose
      presentation
      default-text-scale
      #Documamentations
      doct
      #python
      jupyter
      ob-ipython
      #sql
      jedi
      company-jedi
      sql-sqlline
      #secrets
      password-menu
      consult-gh
      consult-gh-forge
      consult-gh-embark
      #yaml
      whitespace-cleanup-mode
      yaml-pro
      yaml
      yaml-mode
      org-web-tools
      flycheck-yamllint
      terraform-mode
      outline-indent
      # haskell
      ac-haskell-process
      hindent
      flymake-hlint
      flycheck-haskell
      #shm
      pcre2el
      async
      dash
      hl-todo
      flycheck-hl-todo
      kanban
      org-scrum
      org-kanban
      nix-haskell-mode
      haskell-snippets
      company-ghci
      company-quickhelp
      # namespaces
      company-ngram
      #flycheck-languagetool
      writegood-mode
      tempel-collection
      #ox-mdx-deck
      org-contacts
      ellama
      yankpad
      mastodon
      lsp-ltex
      #languagetool
      flycheck-vale
      emojify
      yasnippet-snippets
      #org-caldav
      prettier
      multiple-cursors
      which-key
      alarm-clock
      git-link
      fedi
      totp
      totp-auth
      tree-sitter
      khardel
      gmail2bbdb
      htmlize
      ol-notmuch
      org-msg
      org-caldav
      calfw
      calfw-ical
      calfw-org
      org-vcard
      vdirel
      bbdb
      notmuch-bookmarks
      idris-mode
      toggle-term
      editorconfig
      xterm-color
      vterm
      vterm-toggle
      cedit
      paredit
      detached
      eros
      remind-bindings
      auto-complete
      load-bash-alias
      git-auto-commit-mode
      #smtpmail-multi
      ac-haskell-process
      #workgroups2
      async
      dired-rsync
      dired-rsync-transient
      async-backup
      general
      android-env
      eshell-vterm
      format-all
      nixfmt
      nixpkgs-fmt
      apheleia
      rg
      use-package-hydra
      hydra
      password-store
      dired-subtree
      dired-hide-dotfiles
      deferred
      dash
      org-ql
      elfeed-org
      elfeed-protocol
      elfeed-tube
      elfeed-tube-mpv
      notmuch
      w3m
      ace-link
      emms
      counsel-dash
      #swiper
      org-download
      org-attach-screenshot
      emamux
      marginalia
      embark
      corfu
      consult
      simpleclip
      anzu
      avy
      reformatter
      diminish
      rust-mode
      haskell-mode
      go-mode
      detached
      magit
      ob-nix
      ob-rust
      exec-path-from-shell
      nix-update
      solarized-theme
      almost-mono-themes
      parinfer-rust-mode
      mu4e-alert
      tmux-pane
      magit-todos
      elfeed
      pandoc-mode
      #org-elfeed
      exec-path-from-shell
      #hledger-mode

    ]) ++ (with pkgs.emacsPackages; [
      lsp-jedi
      ormolu
      ob-rust
      ob-nix
      with-editor
      ox-pandoc
      elfeed-webkit
      webkit-color-picker
      epc
      python-environment
      ox-beamer-lecture
      poporg
      icicles
      mmm-mode
      edit-indirect
      gnome-dark-style
      thankful-eyes-theme
    ]) ++ (with epkgs.elpaPackages;
    let
      # for any trivialbuilds where version need be defined as rev
    in
    [
      system-packages
      eglot

      sql-indent
      filladapt
      ement
      adaptive-wrap
      tempel
      yasnippet
      yasnippet-classic-snippets
      crdt
      oauth2
      org-notify
      tramp
      tramp-nspawn
      use-package
      #use-package-ensure-system-package
      ement
      erc
      xclip
      auctex
      org
      undo-tree
      (epkgs.trivialBuild {
        pname = "eglot-x";
        version = "1";
        packageRequires = [ eglot ];
        src = pkgs.fetchFromGitHub {
          owner = "nemethf";
          repo = "eglot-x";
          rev = "b56fbab9754030959f605cccb5d1f2cf7dd07616";
          sha256 = "WHPV4VTq1/ahtJxRCN+qHHCYKE7YvJdyHNMesfhTM8Y=";
        };
      })
      # Trivial builds
      # (epkgs.trivialBuild {
      #   pname = "rustowl";
      #   version = "v0.2.2";
      #   packageRequires = with pkgs; [ cargo rustfmt ];
      #   src = pkgs.fetchFromGitHub {
      #     owner = "cordx56";
      #     repo = "rustowl";
      #     rev = "99bff662d029f41325d72cb43646bb888ca4015c";
      #     sha256 = "ZAqAGOJReATymm2aL0XbXJG+PVhmhliIupEE3/4aGZw=";
      #   };
      # })
      (epkgs.trivialBuild {
        pname = "blog";
        version = "";
        packageRequires = [ epkgs.ox-hugo ];
        src = pkgs.fetchFromGitLab {
          owner = "andreyorst";
          repo = "blog.el";
          rev = "98a530b2d0de4369dce8f3ee5c36ced2477cdd65";
          sha256 = "sha256-f9TaO52fRx5j8nEyMmUgYWK4p9cBeh0pEsAlW1tRUcI=";
        };
      })

      (epkgs.trivialBuild {
        pname = "hledger-mode";
        version = "";
        packageRequires = [ epkgs.popup ];
        src = pkgs.fetchFromGitHub {
          owner = "narendraj9";
          repo = "hledger-mode";
          rev = "5492509a23047f0a1f05a112b47fa34eba7c5e1d";
          sha256 = "sha256-MFBi3bnDoAQklN+Cnkj3UYIaMcwFbbu/mQokQeIqj88=";
        };
      })
      (epkgs.trivialBuild rec {
        pname = "flymake-hledger";
        version = "v0.1.0";
        src = pkgs.fetchFromGitHub {
          owner = "DamienCassou";
          repo = pname;
          rev = "80cffbc70aa72dc9de311e5cf172664f76b4b7e0";
          sha256 = "sha256-ZcSKhdPe643uzwRA5IjdLcDSU1Gd0hEL8CXSVB5/gys=";
          #inherit rev sha256;
        };
      })
      # (epkgs.trivialBuild rec {
      #   pname = "pycarddavel";
      #   version = "v1.0.1";
      #   src = pkgs.fetchFromGitHub {
      #     owner = "DamienCassou";
      #     repo = pname;
      #     rev = "80cffbc70aa72dc9de311e5cf172664f76b4b7e0";
      #     sha256 = "sha256-ZcSKhdPe643uzwRA5IjdLcDSU1Gd0hEL8CXSVB5/gys=";
      #     #inherit rev sha256;
      #   };
      # })
      # (epkgs.trivialBuild rec {
      #   pname = "tp.el";
      #   version = "v1.0.1";
      #   src = pkgs.fetchFromGitHub {
      #     owner = "alphapapa";
      #     repo = pname;
      #     rev = "80cffbc70aa72dc9de311e5cf172664f76b4b7e0";
      #     sha256 = "sha256-ZcSKhdPe643uzwRA5IjdLcDSU1Gd0hEL8CXSVB5/gys=";
      #     #inherit rev sha256;
      #   };
      # })
    ]) ++ (with epkgs.nongnuPackages; [ org-contrib ]) ++ [
      # for ld_lib path store-paths of epkgs
      pkgs.mu

      pkgs.idris
      pkgs.prettierd
      pkgs.nixfmt
      pkgs.tree-sitter
      pkgs.khard
      #pkgs.nixpkgs-fmt
      pkgs.libtool
      pkgs.libvterm
      pkgs.notmuch
      pkgs.w3m
      #pkgs.
      pkgs.rdrview
      pkgs.rss-bridge
      pkgs.hugo
      custom-runtime-env
      pkgs.hledger
      pkgs.dtach
      pkgs.direnv
      pkgs.editorconfig-core-c
      pkgs.emacs-all-the-icons-fonts
      pkgs.nixfmt
      pkgs.python3 # for treemacs
      pkgs.ripgrep
      pkgs.shellcheck
      pkgs.sqlite # for dash-docs
      pkgs.xclip
      #pkgs.xsel
      pkgs.wl-clipboard
      pkgs.wl-clipboard-x11
    ];
  # last block for runtime env path
in
{

  home.file.".emacs.d" = {
    source = ./../emacs.d;
    recursive = true; # link recursively
    #onChange = builtins.readFile = /home/xameer/clone/dot/emacs.d/init.el;
    # for some
    #xecutable = true;  # make all files executable
  };
  home.activation.emacs = {
    before = [ ];
    after = [ ];
    data = "$DRY_RUN_CMD mkdir -p ~/.emacs.d/autosave";
  };

  home.packages = with pkgs;

    [
      jupyter
      gh
      pylint
      yamlfmt
      yamllint
      gnumake # texlive.combine
      # { inherit (texlive) scheme-context; }
      #rust-analyzer
      dtach
      nixpkgs-fmt
      markdownlint-cli2
      wl-clipboard
      xclip
      pandoc
      marksman
      harper
      ripgrep
    ];

  services.emacs = {
    enable = true;
    package =
      flake-inputs.nixpkgsFor.${system}.emacsWithPackagesFromUsePackage {
        config = ./../emacs.d/init.el;
        override = epkgs: epkgs // { org = epkgs.elpaPackages.org; };
        package = config.lib.nixGL.wrap pkgs.emacs-gtk;
        alwaysEnsure = true;
        # extraConfig = ''
        #   ;;;; Set emacs PATH

        #   (setenv "PATH" (concat (getenv "PATH") ":${
        #     lib.makeBinPath emacsPkgs
        #   }"))
        #   ${builtins.concatStringsSep "\n" (builtins.map
        #     (x: ''(setq exec-path (append exec-path '("'' + x + ''/bin")))'')
        #     emacsPkgs)}

        #   ;;;; Done setting PATH
        # '';
        extraEmacsPackages = emacsPkgs;
        # derivation isn't a fn but a set
        #import ./myEmacsPkgs.nix { inherit config pkgs; };
        # also doable- interpolate variables elpa,melpa, epkgs  to call a Perl function from a module
        # also code injection but offline
        # also its simply processing a list and is not parsing elisp for nix ofc.
        #!/usr/bin/perl
        #   use strict;
        # use warnings;
        # my ( $package, $function ) = @ARGV;
        # eval "use $package (); ${package}::$function()";
        # die $@ if $@;

        #execpt that it only gets emacspackages from nixpkgs and not from all melpa packages , which is way more
        #

      };
    client.enable = true;
    #defaultEditor = true;
    socketActivation.enable = true;
    startWithUserSession = "graphical";
  };
  programs.emacs = {
    enable = true;
    #https://unix.stackexchange.com/questions/501302/how-can-i-set-the-java-heap-size-for-elasticsearch-on-nixos
    package =
      flake-inputs.nixpkgsFor.${system}.emacsWithPackagesFromUsePackage {
        config = ./../emacs.d/init.el;
        package = config.lib.nixGL.wrap pkgs.emacs-gtk;
        alwaysEnsure = true;

        extraEmacsPackages = emacsPkgs;
      };
  };
  # systemd.user.services.comacs = {
  #   Unit = {
  #     Description = "Emacs Coding daemon";
  #     X-RestartIfChanged = "false";
  #   };
  #   Service = {
  #     ExecStart =
  #       "${pkgs.bash}/bin/bash -l -c '~/.nix-profile/bin/emacs --fg-daemon=comacs'";
  #     Restart = "on-failure";
  #     SuccessExitStatus = 15;
  #     Type = "notify";
  #     Environment = "EMACS_SERVER_NAME=comacs";
  #   };
  #   Install = { WantedBy = [ "graphical-session.target" ]; };
  # };

  systemd.user.services.emacs.Unit = {
    After = [ "graphical-session-pre.target" ];
    PartOf = [ "graphical-session.target" ];
  };
  xdg.desktopEntries = lib.mkIf pkgs.stdenv.isLinux {
    org-protocol = {
      name = "org-protocol";
      comment = "Intercept calls from emacsclient to trigger custom actions";
      exec =
        "${config.lib.nixGL.wrap pkgs.emacs-gtk}/bin/emacsclient -nc -- %u";
      type = "Application";
      icon = "emacs";
      terminal = false;
      categories = [ "System" ];
      mimeType = [ "x-scheme-handler/org-protocol" ];
    };
  };
}
