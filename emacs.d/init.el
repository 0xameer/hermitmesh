;;; init.el --- This file contains my Emacs configuration
;;; -*- lexical-binding: t -*-

;; Copyright (C) 2024   Tristan de Cacqueray
;; Modded by 0xameer
;; This file is NOT part of Emacs.

;; This  program is  free  software; you  can  redistribute it  and/or
;; modify it  under the  terms of  the GNU  General Public  License as
;; published by the Free Software  Foundation; either version 2 of the
;; License, or (at your option) any later version.

;; This program is distributed in the hope that it will be useful, but
;; WITHOUT  ANY  WARRANTY;  without   even  the  implied  warranty  of
;; MERCHANTABILITY or FITNESS  FOR A PARTICULAR PURPOSE.   See the GNU
;; General Public License for more details.

;; You should have  received a copy of the GNU  General Public License
;; along  with  this program;  if  not,  write  to the  Free  Software
;; Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA 02111-1307
;; USA

;; Version: 0.1
;; Author: Tristan de Cacqueray
;; Keywords: emacs config
;; URL: https://github.com/TristanCacqueray/dot-files
;; License: GNU General Public License >= 3
;; Package-Requires: ((emacs "30"))

;;; Commentary:

;;
;; Below are the settings I like, feel free to report any bad documentations
;; or options I am missing.
;;
;;
;; For the best experience, I recommend building your own Emacs from scratch,
;; one option at a time, checkout these resources:
;; - https://systemcrafters.net/emacs-essentials/absolute-beginners-guide-to-emacs/
;; - https://github.com/purcell/emacs.d
;; debug
;; quote read macro expands into (quote foo), the reader then encounters "foo" and interns a symbol with the name "FOO" (assuming the default readtable case, :upcase)
;;
;; This configuration works with the upcoming Emacs-30,
;; Get it with nix:
;; - nix run github:podenv/devenv#emacs
;;
;; Or build it on RHEL:
;; - dnf config-manager --enable codeready-builder-for-rhel-9-x86_64-rpms
;; - dnf install -y texinfo zlib-devel libgccjit-devel ncurses-devel gnutls-devel libxml2-devel libtree-sitter-devel
;; - git clone --depth 1 -b emacs-30 https://git.savannah.gnu.org/git/emacs.git && cd emacs && ./autogen.sh
;; - ./configure --prefix=/usr/local/emacs --without-all --with-x-toolkit=no --with-native-compilation --with-gpm --with-zlib --enable-link-time-optimization --with-gnutls --with-xml2 --with-modules --with-tree-sitter
;; - make bootstrap && make install

;;; Code:

;; Produce backtraces when errors occur: can be helpful to diagnose startup issues

;; Display
;; profiling
;; Pattern	Indicates
;; setq or setf	State modification
;; defun	New stack frame
;; funcall or apply	Stack usage
;; Recursive calls	Stack depth increas
;; my details
(setq-default
 user-full-name "Sameer Gupta"
 user-mail-address "jasitis@gmail.com"
 mime-edit-pgp-signers '("C9290C2784FA98B480ABABB71FB20D8EE80671178"))

(if (display-graphic-p)
    (progn
      (ignore-errors (set-frame-font "Iosevka Comfy Wide"))
      (ignore-errors (set-fontset-font t '(#x1f300 . #x1fad0) "Noto Color Emoji")))
  (set-face-attribute 'default nil :height 140)
  ;;(load-theme 'tango-dark f)
  )

;; theme to save battery
;; Sync Emacs theme with GNOME's color scheme
(require 'thankful-eyes-theme)
(use-package gnome-dark-style
  ;; Uncomment and set your preferred themes
  :custom
  (gnome-light-theme 'thankful-eyes)  ; default: nil
  (gnome-dark-theme 'solarized-zenburn)     ; default: wombat
  :config
  ;; Set to nil to stop monitoring and disable sync
  (setopt gnome-dark-style-sync t))

(when (or (daemonp)
          window-system)
  (load-theme 'thankful-eyes)
  (if (eq window-system 'x)
      (setq-default line-spacing 0.2)
    (progn
      (ignore-errors (set-frame-font "Iosevka Comfy Wide" ))
      (ignore-errors (set-fontset-font t '(#x1f300 . #x1fad0) "Noto Color Emoji")))
    (set-face-attribute 'default nil :height 140)
    )
  (setq frame-background-mode 'light)
  (mapc 'frame-set-background-mode (frame-list)))


;;; display
(let ((line (face-attribute 'mode-line :underline)))
  (set-face-attribute 'mode-line          nil :overline   line)
  (set-face-attribute 'mode-line-inactive nil :overline   line)
  (set-face-attribute 'mode-line-inactive nil :underline  line)
  (set-face-attribute 'mode-line          nil :box        nil)
  (set-face-attribute 'mode-line-inactive nil :box        nil))

;; end of display
(setq debug-on-error t)
;;(setq dired-use-ls-dired nil)
;; coding system
(setq locale-coding-system 'utf-8)
(set-terminal-coding-system 'utf-8-unix)
(set-keyboard-coding-system 'utf-8)
(set-selection-coding-system 'utf-8)
(prefer-coding-system 'utf-8)

;;; earlt init and use-package


(let ((normal-gc-cons-threshold (* 20 1024 1024))
      (init-gc-cons-threshold (* 128 1024 1024)))
  (setq gc-cons-threshold init-gc-cons-threshold)
  ;; void var
  ;; (add-hook 'emacs-startup-hook
  ;;           (lambda () (setq gc-cons-threshold normal-gc-cons-threshold)))
  )



(require 'package)
(package-initialize)
(eval-when-compile
  (require 'use-package))

(unless (getenv "NIX_PATH")
  (unless package-archive-contents (package-refresh-contents))
  ;;(require 'use-package-ensure)
  ;;(setq use-package-always-ensure t)
  )
;; NIX related
(dolist (path load-path)
  (when (string-match-p "/nix/store/[a-z0-9]\\{32\\}-emacs-packages-deps.*" path)
    (dolist (autoload-file (directory-files path t "-autoloads.el"))
      (with-demoted-errors "init.el error: %s"
        (load autoload-file nil t)))))
;; modules dir
(add-to-list 'load-path (concat user-emacs-directory "lisp/"))
(add-to-list 'load-path (concat user-emacs-directory "yasnippets/"))
;;(add-to-list 'load-path (concat ocamlformat-location "/share/emacs/site-lisp"))
(setq package-enable-at-startup nil)
(setq package-native-compile t)
(setq warning-minimum-level :emergency)
(setq use-package-verbose t)

(fset #'jsonrpc--log-event #'ignore)

(when (native-comp-available-p)
  (setq native-comp-async-report-warnings-errors 'silent) ; Emacs 28 with native compilation
  (setq native-compile-prune-cache t)) ; Emacs 29

(setq warning-suppress-log-types '((comp) (bytecomp)))
(setq native-comp-async-report-warnings-errors 'silent)

;;(use-package diminish)
;; org mode directories
(setq my/org-agenda-directory "~/org/gtd/")
;;(setq wg-session-file "~/.emacs.d/.emacs_workgroups")
(require 'cl-lib)
(require 'find-lisp)
(defun my/find-org-files (directory)
  (find-lisp-find-files directory "\.org$"))
;; Text sacale

(defun my-presentation-on ()
  (helm-mode -1)
  ;; (global-display-line-numbers-mode -1)
  ;;(ido-ubiquitous-mode 1)
  ;;(bind-key "M-x" #'smex)
  )

(defun my-presentation-off ()
  ;;(ido-ubiquitous-mode -1)
  ;; (global-display-line-numbers-mode 1)
  (helm-mode 1)
  ;;(bind-key "M-x" #'helm-smex)
  )

(add-hook 'presentation-on-hook #'my-presentation-on)
(add-hook 'presentation-off-hook #'my-presentation-off)

;;; project workspace and templates



;; last attempt for the day worked using progn instead of hooks
(progn
  (require 'doct)
  (require 'org-capture)
  (let ((org-capture-templates
         ;; let bindings can have only one val : fixed poind
         (doct `(
                 ("project test" :keys "p"
                  :file "/tmp/projects.org"
                  :function ,(defun +org-capture-project-heading ()
                               (let ((project-root
                                      (when-let ((proj (project-current t)))
                                        (expand-file-name (project-root proj)))))
                                 (if project-root
                                     (let ((headline
                                            (org-find-exact-headline-in-buffer project-root)))
                                       (goto-char (or headline (point-max)))
                                       (unless headline (insert "* " project-root))
                                       (org-capture-put :target-entry-p t))
                                   (user-error "No project selected"))))
                  :template "* TODO testing %?")
                 ;; (("Markdown Capture"
                 ;;   :keys "c"
                 ;;   :type plain
                 ;;   :file
                 ;;   ,#'(lambda () (find-a-markdown-file-for-capture "Capture into: "))
                 ;;   :function
                 ;;   ,#'(lambda ()) ;; should set point in file appropriately, but how?
                 ;;   :empty-lines-before 1
                 ;;   :template "# %?"))
                 )
               )
         ))
    (org-capture nil "p")))

(setq org-capture-templates
      `(
        ("i" "inbox" entry (file ,(concat my/org-agenda-directory "inbox.org"))
         "* TODO %?\n")
        ("a" "appointment" entry (file "~/org/gtd/calendars/personal.org" ))
        ("e" "email" entry (file+headline ,(concat my/org-agenda-directory "inbox.org") "Emails")
         "* TODO [#B] %a" :immediate-finish t)
        ("o" "Posts" (file+datetree (concat org-directory  "~/blog/content/posts/my-post.org")
                                    "* TODO %^{Description} %^g\n%?\nAdded: %U"))
        ("l" "link" entry (file ,(concat my/org-agenda-directory "inbox.org"))
         "* TODO %(org-cliplink-capture)" :immediate-finish t)
        ("d" "org-protocol-capture" entry (file ,(concat my/org-agenda-directory "inbox.org"))
         "* TODO [[%:link][%:description]]\n\n %i" :immediate-finish t)))
;;;


;;; org beamer
;;(require 'org-beamer-lecture)

;;; zsh and paths


(when (fboundp 'scroll-bar-mode)
  (scroll-bar-mode 0))
(when (fboundp 'tool-bar-mode)
  (tool-bar-mode 0))
(menu-bar-mode 0)
;;; related to nixos/nix
(when (file-exists-p "~/.nix-defexpr")
  (setenv "NIX_PATH" (format "nixpkgs=%s/.nix-defexpr/channels_root/nixos/nixpkgs" (getenv "HOME"))))

(if
    (string-equal system-type "gnu/linux")
    (progn
      ;; Ensure that the executable path is OK. No need
      (use-package dbus)
      ))
;; (when (file-exists-p "~/.nix-profile")
;;   (setenv "NIX_SSL_CERT_FILE" (format "%s/.nix-profile/etc/ssl/certs/ca-bundle.crt" (getenv "HOME"))))
;; for darwin gui
;;(when (require 'exec-path-from-shell nil t)   (exec-path-from-shell-initialize))
;; my best guess
;;(require 'my-tramp)
;;(require 'my-spaces)
;;(require 'my-pastebin)
;; via tailor
(use-package which-key
  :ensure t
  :config
  (which-key-mode))

;; Not impressed by having to do this, but I can't figure out from
;; General's docs how to effectively get same behavior for common
;; prefix keys that are not individually bound to something.
;; (which-key-add-key-based-replacements
;;   "s-l a" "alarm")
(use-package exec-path-from-shell
  :demand
  :commands exec-path-from-shell-initialize
  :if (not (memq system-type '(cygwin windows-nt)))
  :custom
  (exec-path-from-shell-arguments '("-l"))
  :config
  (exec-path-from-shell-initialize))
;;; auth
(cond ((eq system-type 'gnu/linux)
       (string-match " nixos " (shell-command-to-string "uname -a")
                     (when (daemonp)
                       ;;(exec-path-from-shell-initialize)
                       ))
       ;; (add-to-list 'exec-path "/run/current-system/sw/bin")
       ;; (add-to-list 'exec-path "/etc/profiles/per-user/xameer/bin")
       ;; (add-to-list 'exec-path "/run/current-system/sw/bin/bash")
       ;; (add-to-list 'exec-path "/usr/bin/env")
       (setenv "SSH_AUTH_SOCK" (expand-file-name "ssh-agent" (getenv "XDG_RUNTIME_DIR")))
       (if (display-graphic-p) "x"   "nox"))
      (t (error "Unsupported window-system") nil)
      ;;(exec-path-from-shell-initialize)
      )
;; (defvar nixos-p
;;   (s-contains-p "NixOS" (shell-command-to-string "uname -a")))

;; (when nixos-p
;;   (let ((nix-treesit-lib-path
;;          (expand-file-name
;;           "lib"
;;           (string-replace
;;            "\"" ""
;;            (string-trim
;;             (shell-command-to-string
;;              "nix eval nixpkgs#emacsPackages.treesit-grammars.with-all-grammars.outPath"))))))
;;     (setf treesit-extra-load-path (list nix-treesit-lib-path))))
;;; default.el

;;; emacs defaults
(setq-default
 inhibit-startup-buffer-menu t
 inhibit-startup-screen t
 inhibit-startup-echo-area-message t
 initial-buffer-choice nil
 initial-scratch-message nil

 load-prefer-newer t
 require-final-newline t
 create-lockfiles nil
 vc-follow-symlinks t

 select-enable-primary t
 select-enable-clipboard nil

 tab-width 4
 tab-always-indent 'complete
 indent-tabs-mode nil

 recentf-max-saved-items 1024

 indicate-buffer-boundaries 'left

 scroll-step 1
 scroll-conservatively 100

 visible-bell nil

 mouse-yank-at-point t

 kill-do-not-save-duplicates t

 comint-input-ignoredups t

 fill-column 120

 sentence-end-double-space nil

 frame-title-format (list '(buffer-file-name "%f" (dired-directory dired-directory "%b")))

 read-process-output-max (* 4 1024 1024)
 process-adaptive-read-buffering nil

 auth-sources '("~/.authinfo.gpg" "~/.local/share/password-store/")


 ispell-program-name "aspell"

 dired-auto-revert-buffer t

 dired-dwim-target t

 bookmark-save-flag 1

 ediff-window-setup-function 'ediff-setup-windows-plain

 enable-recursive-minibuffers t

 apropos-do-all t
 )

;; (auth-source-search
;;  :host "gitlab.com/api/v4"
;;  :user "xameer^forge")
;;(require 'password-menu)
;; methodologies
;;(require 'magit-todos)

;;; packages
(require 'dash)
(require 'kanban)
;;(require org-kanban)
(use-package with-editor
  ;; comment out after block if needed
  :after (vterm)
  :init
  (progn
    (add-hook 'shell-mode-hook  'with-editor-export-editor)
    (add-hook 'eshell-mode-hook 'with-editor-export-editor)
    (add-hook 'vterm-mode-hook 'with-editor-export-editor)))


(use-package magit-todos
  :after magit
  :config (magit-todos-mode 1))
(use-package embark-consult
  :ensure t
  :hook
  (embark-collect-mode . consult-preview-at-point-mode))

;; (use-package consult-gh
;;   :after consult)
;; (use-package consult-gh-forge
;;   :after consult-gh
;;   :config
;;   (consult-gh-forge-mode +1))
;; ;;; enable embark actions
;; (use-package consult-gh-embark
;;   :config
;;   (consult-gh-embark-mode +1))

;; (use-package use-package-ensure-system-package
;;   :ensure t
;;   )

;;; leader keys ;;
(use-package remind-bindings   :hook (after-init . remind-bindings-initialise)   :bind (("C-c C-d" . 'remind-bindings-togglebuffer)
                                                                                        ;; toggle buffer
                                                                                        ("C-c M-d" . 'remind-bindings-specific-mode)))
;; buffer-specific only

;;;
;; dired ;;


(defun my/dired-mode-hook ()
  (setq-local truncate-lines t))

;; (use-package general
;;   :functions (general-unbind general-define-key)
;;   :config (progn
;; 	    (general-override-mode +1)
;;             (when (eq system-type 'darwin)
;;               (general-unbind "s-x"))))


(require 'xclip)

(use-package default-text-scale
  :ensure t
  :config
  (setq default-text-scale-amount 12)
  :bind
  ;; Plus makes it better
  ("M-+" . default-text-scale-increase)
  ;; Underscore makes it smaller (- is already bound)
  ("M-_" . default-text-scale-decrease))


(use-package yasnippet
  :custom
  (yas-prompt-functions '(yas-ido-prompt))
  :config
  (use-package yasnippet-snippets)
  (yas-global-mode t)
  (add-to-list #'yas-snippet-dirs (locate-user-emacs-file "snippets"))
  (yas-reload-all)) ; Reload all snippets after loading the package
(use-package yankpad
  :ensure t
  :defer 10
  :init
  (setq yankpad-file "~/org/yankpad.org"))
(use-package dash
  :ensure t ; Make sure the package is installed

  :config

  (setq dash-default-browser "eww") ; Configure the default browser used by dash

  )


(use-package rg
  :ensure t
  :ensure-system-package rg
  )

(use-package rx
  :ensure nil
  :defer t
  )

(use-package dired
  :bind ("C-x C-j" . dired-jump)
  :config
  (use-package dired-x
    :init (setq-default dired-omit-files-p t)
    :config
    (add-to-list 'dired-omit-extensions ".DS_Store"))
  (customize-set-variable 'diredp-hide-details-initially-flag nil)
  (use-package dired-aux
    :init
    (use-package dired-async
      :ensure async))
  (put 'dired-find-alternate-file 'disabled nil)
  (setq ls-lisp-dirs-first t
        dired-recursive-copies 'always
        dired-recursive-deletes 'always
        dired-dwim-target t
        dired-ls-F-marks-symlinks t
        delete-by-moving-to-trash t
        global-auto-revert-non-file-buffers nil
        wdired-allow-to-change-permissions t)
  )

(autoload 'dired-async-mode "dired-async.el" nil t)
(dired-async-mode 1)
(use-package dired-rsync
  :bind
  (:map dired-mode-map
        ("C-c C-r" . dired-rsync)))

(use-package dired-rsync-transient
  :bind (:map dired-mode-map
              ("C-c C-x" . dired-rsync-transient)))
;; add this hook to dir-local.el
;; first install it
;; (add-hook 'after-save-hook #'async-backup)
;; (advice-add 'recentf-save-list
;;             :before (lambda (&rest args) (async-backup recentf-save-file)))

(use-package dired-narrow
  :ensure t
  )
(use-package dired-collapse
  :ensure t
  :init
  (add-hook 'dired-mode-hook 'dired-collapse-mode))


(autoload 'bash-completion-dynamic-complete
  "bash-completion"
  "BASH completion hook")
(add-hook 'shell-dynamic-complete-functions
          'bash-completion-dynamic-complete)

;;shell and term related;;

(setq explicit-shell-file-name "/etc/profiles/per-user/xameer/bin/zsh")
(setq shell-file-name "zsh")
;;(setq shell-command-switch "-ic")
(setq eshell-scroll-to-bottom-on-output t)
(setq explicit-zsh-args '("-l")) ; it's a login shell so it sources .zprofile
(defun zsh-shell-mode-setup ()
  (setq-local comint-process-echoes t)) ; no command echo
(add-hook 'shell-mode-hook #'zsh-shell-mode-setup)

(setenv "PAGER" "cat")
(setenv "TERM" "xterm-256color")

;; tmux ;;

(use-package load-bash-alias
  :ensure t
  :config
  (setq load-bash-alias-bashrc-file "~/.bashrc")
  (setq load-bash-alias-exclude-aliases-regexp "^alias magit\\|^alias oc"))
(use-package nix-mode
  :ensure-system-package nixfmt
  ;;:init (exec-path-from-shell-initialize)
  )
(use-package nixpkgs-fmt
  :ensure-system-package nixpkgs-fmt
  ;;:init (exec-path-from-shell-initialize)
  :hook (nix-mode . nixpkgs-fmt-on-save-mode)
  )
(defvar my-nix-format-on-save t
  "Format nix buffers on save")
;; (setq editorconfig-trim-whitespaces-mode
;;       'ws-butler-mode)
(use-package editorconfig
  :init
  (setq editorconfig-lisp-use-default-indent t)   ; restores alignment for elisp
  :demand
  :custom
  (editorconfig-trim-whitespaces-mode 'ws-butler-mode)
  :config
  (editorconfig-mode 1))
;; paredit and cedit
(require 'cedit)
(require 'paredit)
(defun my/cedit-space-delimiter-p (endp delimiter)
  "Don't insert a space before delimiters in c-style modes"
  (not cedit-mode))
(add-to-list 'paredit-space-for-delimiter-predicates #'ap/cedit-space-delimiter-p)
;; end of snip

(defun my/run-command-on-file-in-place (cmd)
  "Run CMD on the current file and replace its contents"
  (call-process-shell-command
   (format "%s %s" cmd (buffer-file-name)) nil 0)
  (revert-buffer t))

(defun my/maybe-format-nix-in-place ()
  "Run nixpkgs-fmt on the current file and replace its contents"
  (interactive)
  (when my-nix-format-on-save
    (my/run-command-on-file-in-place "nixpkgs-fmt")))
(use-package format-all
  :defer 10
  :hook ('prog-mode-hook)
  ;;:gfhook #'format-all-ensure-formatter
  :init (progn
          (advice-add 'format-all-ensure-formatter
                      :around #'quiet)
          (defun turn-off-format-all-mode ()
            (when format-all-mode
              (format-all-mode -1))))
  :config (progn
            (setq format-all-show-errors nil)))

(use-package ormolu
  :hook (haskell-mode . ormolu-format-on-save-mode)
  :bind
  (:map haskell-mode-map
        ("C-c r" . ormolu-format-buffer)))

(use-package apheleia
  :defer 11                             ; load after format-all for hook ordering?
  ;;:init (exec-path-from-shell-initialize)
  :hook 'prog-mode-hook
  :config (progn
            (setf (alist-get 'shfmt apheleia-formatters)
                  '("shfmt"))
            (setq apheleia-formatters
                  (append apheleia-formatters '((nixpkgs-fmt "nixpkgs-fmt")
                                                ;;(ormolu . ("ormolu" "--stdin-input-file" filepath)
                                                (prettier-gotmpl
                                                 ("prettier" "--stdin-filepath" filepath
                                                  "--parser=go-template" (apheleia-formatters-js-indent "--use-tabs" "--tab-width"))))))
            (setf (alist-get 'go-ts-mode apheleia-mode-alist)
                  '(goimports))
            (setq apheleia-mode-alist (append apheleia-mode-alist '((nix-ts-mode . nixpkgs-fmt)
                                                                    (nix-mode . nixpkgs-fmt)
                                                                    (yaml-mode . yamlfmt)
                                                                    ;;(haskell-mode . ormolu)
                                                                    (rust-mode . rustfmt)
                                                                    ;;(javascript-mode .)
                                                                    (go-ts-mode . prettier-gotmpl)
                                                                    )))
            (add-hook 'apheleia-mode-hook #'turn-off-format-all-mode))
  :init (progn
          (apheleia-global-mode +1)))

;; (when (eq system-type 'gnu/linux)
;; (string-match " nixos " (shell-command-to-string "uname -a"))
;;       )
;; chat
(use-package erc
  :custom
  (erc-autojoin-channels-alist '(("freenode.net" "#elvish" "#hammerspoon"
                                  "#org-mode")))
  (erc-autojoin-timing 'ident)
  (erc-fill-function 'erc-fill-static)
  (erc-fill-static-center 22)
  (erc-hide-list '("JOIN" "PART" "QUIT"))
  (erc-lurker-hide-list '("JOIN" "PART" "QUIT"))
  (erc-lurker-threshold-time 43200)
  (erc-nick "zzamboni")
  (erc-prompt-for-nickserv-password nil)
  (erc-server-reconnect-attempts 5)
  (erc-server-reconnect-timeout 3)
  (erc-track-exclude-types '("JOIN" "MODE" "NICK" "PART" "QUIT"
                             "324" "329" "332" "333" "353" "477"))
  :config
  (add-to-list 'erc-modules 'notifications)
  (add-to-list 'erc-modules 'spelling)
  (erc-services-mode 1)
  (erc-update-modules))
;; machine irc.libera.chat login NICK password ***
;;(setq telega-symbol-unread "\U0001f10c")
(setq telega-use-tracking-for '(or unmuted mention))

;; (load-file (let ((coding-system-for-read 'utf-8))
;;              (shell-command-to-string "agda-mode locate")))
(use-package dart-mode)

(use-package lsp-dart
  :hook (dart-mode . lsp)
  :bind (:map lsp-mode
              ("C-M-x" . lsp-dart-dap-flutter-hot-reload)))

(use-package company-org-block
  :ensure t
  :custom
  (company-org-block-edit-style 'auto) ;; 'auto, 'prompt, or 'inline
  :hook ((org-mode . (lambda ()
                       (setq-local company-backends '(company-org-block))
                       (company-mode +1)))))
(use-package lua-mode
  :ensure t
  :defer t
  :mode "\\.lua\\'")
;; ob-racket too
(require 'dr-racket-like-unicode)
(use-package flymake-racket
  :ensure t
  :commands (flymake-racket-add-hook)
  :init
  (add-hook 'scheme-mode-hook #'flymake-racket-add-hook)
  (add-hook 'racket-mode-hook #'flymake-racket-add-hook))
(require 'flymake-python-pyflakes)
;; (add-hook 'python-mode-hook 'flymake-python-pyflakes-load)

(use-package racket-mode
  :ensure t
  :mode "\\.rkt[dl]?\\'"
  :hook (racket-repl-mode . electric-pair-local-mode)
  :config
  (set-face-attribute 'racket-debug-break-face nil :background (face-attribute 'error :foreground) :foreground (face-attribute 'default :background))
  (set-face-attribute 'racket-debug-result-face nil :foreground (face-attribute 'font-lock-comment-face :foreground) :box nil)
  (set-face-attribute 'racket-debug-locals-face nil :foreground (face-attribute 'font-lock-comment-face :foreground) :box nil)
  (set-face-attribute 'racket-selfeval-face nil :foreground (face-attribute 'default :foreground))

  )

(use-package telega
  :commands telega
  :config
  (setq telega-use-tracking-for '(or unmuted mention)
        telega-completing-read-function #'completing-read
        telega-msg-rainbow-title t
        telega-chat-fill-column 75)

  ;; (when (eq dw/current-distro 'void)
  ;;   (setq telega-server-libs-prefix "/usr"))
  )
(defun erc-libera ()
  (interactive)
  (erc-tls :server    "irc.libera.chat"
           :port      6697
           :nick      "NICK"
           :full-name "FULL_NAME"))
(use-package ement
  :commands ement-connect
  :custom
  (ement-notify-dbus-p nil) ;; Turn off notifications
  (ement-sessions-file "~/.cache/ement.el")
  (ement-room-list-default-keys
   '(;; Group all invitations (this group will appear first since the rooms are
     ;; already sorted first).
     ((membership :status 'invite))

     ;; Group all left rooms (this group will appear last, because the rooms are already
     ;; sorted last).
     ((membership :status 'leave))

     ;; Group all favorite rooms, which are already sorted first.
     (favourite)

     ;; Group all low-priority rooms, which are already sorted last.
     (low-priority)

     ;; Group other rooms which are unread.
     (unread)
     (people)
     freshness)))


;;; torrents
(use-package torrent-mode
  :mode ("\\.torrent\\'" . 'torrent-mode))
(use-package aria2
  :custom
  (aria2-start-rpc-server t))
(defun torrent-do-download-selected (dest-dir)
  "Download ARG entries."
  (interactive
   (list (read-directory-name "Directory: "
                              (or (dired-dwim-target-directory)
                                  aria2-download-directory)
                              nil
                              t))
   'torrent-mode)
  ;; ensure aria2 is started
  (with-current-buffer (get-buffer-create aria2-list-buffer-name)
    (aria2-mode))
  (addTorrent aria2--cc original-buffer-file-name
              :select-file (seq-map #'car (tablist-get-marked-items))
              :dir (expand-file-name dest-dir)))
;;; end of torrents

(use-package pdf-tools
  ;;:custom
  ;; (pdf-info-epdfinfo-program (car (file-expand-wildcards (concat "/etc/profiles/per-user/" (getenv "USER") "/share/emacs/site-lisp/elpa/pdf-tools-*/epdfinfo"))))
  :init
  (pdf-loader-install))
;; vcf and ics
;; (defvar my/org-contacts-template "* %(org-contacts-template-name)
;; :PROPERTIES:
;; :ADDRESS: %^{289 Cleveland St. Brooklyn, 11206 NY, USA}
;; :BIRTHDAY: %^{yyyy-mm-dd}
;; :EMAIL: %(org-contacts-template-email)
;; :NOTE: %^{NOTE}
;; :END:" "Template for org-contacts.")
(use-package org-contacts
  :ensure nil
  :after org
  :custom
  (org-contacts-files '("~/org/contacts.org"))
  ;;  fixme
  ;; :config
  ;; (add-to-list 'org-capture-templates `'(("K" "Contact" entry (file+headline "~/.personal/agenda/contacts.org" "Friends"),
  ;;                                       my/org-contacts-template
  ;;                                       :empty-lines 1)))
  )

;; langtool
;; (use-package langtool
;;   :init
;;   (setq langtool-java-bin "/etc/profiles/per-user/xameer/bin/java")
;;   (setq langtool-language-tool-jar "/etc/profiles/per-user/xameer/share/languagetool.jar")
;;   (setq langtool-language-tool-server-jar "/etc/profiles/per-user/xameer/share/languagetool-server.jar")
;;   (setq langtool-server-user-arguments '("-p" "15151"))
;;   (setq langtool-http-server-host "localhost")
;;   (setq langtool-http-server-port "7032")
;;   (setq languagetool-java-arguments '("-Dfile.encoding=UTF-8"
;;                                       "-cp" "${pkgs.languagetool}/share/")
;;         languagetool-java-bin "${pkgs.jdk23_headless}/bin/java"
;;         languagetool-console-command "${pkgs.languagetool}/share/languagetool-commandline.jar"
;;         languagetool-server-command "${pkgs.languagetool}/share/languagetool-server.jar")
;;   )



;; (use-package flycheck-languagetool
;;   :hook
;;   (text-mode . (lambda () (require 'flycheck-languagetool)))

;;   :init
;;   (setq flycheck-languagetool-server-jar "/etc/profiles/per-user/xameer/share/languagetool-server.jar")
;;   (setq flycheck-languagetool-server-port "15151")
;;   (setq flycheck-languagetool-language "en-US"))


;;deprecated lsp-grammarly
(use-package writegood-mode
  :ensure
  :config
  (require 'writegood-mode)
  ;;(global-set-key "\C-cg" 'writegood-mode)
  (writegood-weasels-turn-on)
  (writegood-passive-voice-turn-on)
  (writegood-duplicates-turn-on)
  (add-hook 'text-mode-hook 'writegood-mode))

(use-package mastodon
  :ensure t
  :config
  (mastodon-discover))


(setq mastodon-instance-url "https://mathstodon.xyz"
      mastodon-active-user "xameer")
(use-package emojify
  :hook (after-init . global-emojify-mode))
;;(use-package mastodon-async)
;;(require 'mastodon-async)

(use-package oauth2)
;; (use-package oauth2-auto)

;; (use-package org-caldav
;;   :demand t
;;   :after (org oauth2 )
;;   :config
;;   ;; setup calendar from secrets file
;;   ;; (setq org-caldav-url (ic/get-secret "calendar.personal.url"))
;;   ;; (setq org-caldav-calendar-id (ic/get-secret "calendar.personal.id"))

;;   ;; new calendar entries should go in the right inbox
;;   ;; (setq org-caldav-inbox org-default-notes-file)
;;   ;; use zetian task list for the calendar
;;   ;; (setq org-caldav-files (list (concat org-roam-directory "special/zetian-tasks.org")))
;;   ;; (setq org-caldav-files org-id-files)

;;   ;; testing
;;   (setq org-caldav-oauth2-client-id (ic/get-secret "email.personal.client-id"))
;;   (setq org-caldav-oauth2-client-secret (ic/get-secret "email.personal.client-secret"))
;;   (setq org-caldav-url 'google)
;;   (setq org-caldav-calendar-id (ic/get-secret "email.personal.calendar-id"))
;;   (setq org-caldav-inbox "~/org/test.org")
;;   (setq org-caldav-files nil)
;; vps and collaborator
(use-package crdt
  :ensure t)
;; (use-package org-caldav
;;   :init
;;   ;; This is the sync on close function; it also prompts for save after syncing so
;;   ;; no late changes get lost
;;   (defun org-caldav-sync-at-close ()
;;     (org-caldav-sync)
;;     (save-some-buffers))

;;   ;; This is the delayed sync function; it waits until emacs has been idle for
;;   ;; "secs" seconds before syncing.  The delay is important because the caldav-sync
;;   ;; can take five or ten seconds, which would be painful if it did that right at save.
;;   ;; This way it just waits until you've been idle for a while to avoid disturbing
;;   ;; the user.
;;   (defvar org-caldav-sync-timer nil
;;     "Timer that `org-caldav-push-timer' used to reschedule itself, or nil.")
;;   (defun org-caldav-sync-with-delay (secs)
;;     (when org-caldav-sync-timer
;;       (cancel-timer org-caldav-sync-timer))
;;     (setq org-caldav-sync-timer
;;           (run-with-idle-timer
;;            (* 1 secs) nil 'org-caldav-sync)))

;;   ;; Actual calendar configuration edit this to meet your specific needs
;;   (setq org-caldav-url "put_your_caldav_url_here")
;;   (setq org-caldav-calendars
;;         '((:calendar-id "desk-org"
;;                         :files ("~/path-to-file.org" "~/path-to-file-2.org")
;;                         :inbox "~/Calendars/org-caldav-inbox.org")
;;           (:calendar-id "shared_cal1"
;;                         :files ("~/Calendars/shared_cal1.org")
;;                         :inbox "~/Calendars/shared_cal1.org")
;;           (:calendar-id "default"
;;                         :files ("~/Calendars/shared_cal2.org")
;;                         :inbox "~/Calendars/shared_cal2.org")))
;;   (setq org-caldav-backup-file "~/org-caldav/org-caldav-backup.org")
;;   (setq org-caldav-save-directory "~/org-caldav/")

;;   :config
;;   (setq org-icalendar-alarm-time 1)
;;   ;; This makes sure to-do items as a category can show up on the calendar
;;   (setq org-icalendar-include-todo t)
;;   ;; This ensures all org "deadlines" show up, and show up as due dates
;;   (setq org-icalendar-use-deadline '(event-if-todo event-if-not-todo todo-due))
;;   ;; This ensures "scheduled" org items show up, and show up as start times
;;   (setq org-icalendar-use-scheduled '(todo-start event-if-todo event-if-not-todo))
;;   ;; Add the delayed save hook with a five minute idle timer
;;   (add-hook 'after-save-hook
;;             (lambda ()
;;               (when (eq major-mode 'org-mode)
;;                 (org-caldav-sync-with-delay 300))))
;;   ;; Add the close emacs hook
;;   (add-hook 'kill-emacs-hook 'org-caldav-sync-at-close))
;;   ;; setup authinfo
;;   (setq epg-pinentry-mode 'loopback)
;;   (setq plstore-cache-passphrase-for-symmetric-encryption t)

;;   ;; work mostly silently, but ask before deleting org entries
;;   (setq org-caldav-show-sync-results nil)
;;   (setq org-caldav-delete-org-entries 'ask)
;;   (setq org-caldav-delete-calendar-entries 'always)

;;   ;; setup how timestamps are used and silence extra title prefixes
;;   (setq org-icalendar-use-scheduled
;;         '(event-if-todo-not-done event-if-not-todo))
;;   (setq org-icalendar-use-deadline
;;         '(todo-due event-if-todo-not-done event-if-not-todo))
;;   (setq org-icalendar-scheduled-summary-prefix "")
;;   (setq org-icalendar-deadline-summary-prefix "")
;;   (setq org-icalendar-include-sexps nil)

;;   ;; `org-id-files' seems to get polluted with both expanded and non-expanded
;;   ;; file names, so clean it up before calling `org-caldav-sync'.
;;   (defun ic/calendar-sync ()
;;     "Sync org calendars with cloud."
;;     (interactive)
;;     ;; do not evaluate babel blocks
;;     (let ((org-export-use-babel nil))
;;       ;; update roam files
;;       (org-roam-update-org-id-locations)
;;       ;; clean up `org-id-files'
;;       (ic/clean-org-id-locations)
;;       ;; do the actual sync
;;       (org-caldav-sync)))
;;   )


;; Vterm ;;
(use-package eshell
  :commands (eshell eshell-exec-visual)
  :init
  (when (eq system-type 'gnu/linux)
    (defun my/nixos-clean ()
      (interactive)
      (eshell-exec-visual "sudo" "nix develop -j 50 .#dot" "dot-clean")))

  (if (eq system-type 'darwin)
      (defun my/darwin-rebuild ()
        (interactive)
        (eshell-exec-visual "darwin-rebuild" "switch" "--flake" my/dotfiles-directory)))

  :config
  (require 'em-term)
  (with-eval-after-load 'em-term
    (add-to-list 'eshell-visual-commands "nethack")
    (setq eshell-destroy-buffer-when-process-dies t)))
(use-package eshell-vterm
  ;;:load-path "site-lisp/eshell-vterm"
  :demand t
  :after eshell
  :config
  (eshell-vterm-mode))
;; built-in
(use-package ansi-term
  :commands (ansi-term)
  :config)
;; end of buil-in
;; fix me
;;  tramp-persistency-file-name (expand-file-name "tramp" fn/cache-dir)
(setq tramp-default-user (getenv "USER")
      tramp-verbose 6
      tramp-ssh-controlmaster-options
      "-o ControlMaster=auto -o ControlPath='tramp.%%C' -o ControlPersist=no")
(use-package vterm
  :ensure t
  ;;:init (exec-path-from-shell-initialize)
  :commands (vterm)
  :custom
  (vterm-shell "/run/current-system/sw/bin/zsh")
  :config
  (setq term-prompt-regexp "^[^#$%>\n]*[#$%>] *")
  ;;(setq vterm-shell "zsh")
  (setq vterm-max-scrollback 10000)
  (dotimes (fkey 12)
    (define-key vterm-mode-map (kbd (format "<f%d>" (1+ fkey))) nil))
  (define-key vterm-mode-map (kbd "C-p") nil)
  (define-key vterm-mode-map (kbd "M-`") nil)  ; toggle-side-window

  (setq vterm-shell (if (eq system-type 'gnu/linux) "zsh" "bash"))
  (setq vterm-tramp-shells '(("docker" "/bin/sh")
                             ("ssh" "/bin/bash")
                             ("sshx" "/bin/bash")))
  :hook
  (vterm-mode . goto-address-mode)
  :bind
  ("C-c t" . vterm))

(use-package
  vterm-toggle
  :after vterm
  :demand t
  :bind
  (:map
   vterm-mode-map
   ("<escape>" . vterm-send-C-c)
   ("M-T" . vterm-toggle)
   ("M-R" . vterm-toggle-cd)
   ("M-n" . vterm-toggle-forward)
   ("M-p" . vterm-toggle-backward))
  (:map global-map ("M-T" . vterm-toggle) ("M-R" . vterm-toggle-cd))
  :config
  (define-key vterm-mode-map (kbd "M-T") 'vterm-toggle)
  (define-key vterm-mode-map (kbd "M-R") 'vterm-toggle-cd)

  (setq vterm-toggle-scope 'dedicated)
  (setq vterm-toggle-project-root t)
  (setq vterm-toggle-cd-auto-create-buffer nil)
  (setq vterm-toggle-reset-window-configration-after-exit t)
  (setq vterm-toggle-fullscreen-p nil)
  (setq vterm-toggle-hide-method 'bury-all-vterm-buffer)
  (add-to-list
   'display-buffer-alist
   '((lambda (buffer-or-name _)
       (let ((buffer (get-buffer buffer-or-name)))
         (with-current-buffer buffer
           (or (equal major-mode 'vterm-mode)
               (string-prefix-p
                vterm-buffer-name (buffer-name buffer))))))
     (display-buffer-reuse-window display-buffer-in-direction)
     (direction . bottom)
     (dedicated . t)
     (reusable-frames . visible)
     (window-height . 0.3)
     (window-width . 0.3)))

  ;; Function to get project root without prompting
  (defun my/get-project-root ()
    (or (when (fboundp 'project-root)
          (when-let* ((project (project-current nil)))
            (project-root project)))
        (when (fboundp 'projectile-project-root)
          (projectile-project-root))
        ;; Fallback: look for nearest .git directory (handles submodules)
        (when-let ((git-dir (locate-dominating-file default-directory ".git")))
          (expand-file-name git-dir))
        default-directory))

  ;; Override vterm-toggle--new
  (defun vterm-toggle--new (&optional buffer-name)
    "New vterm buffer."
    (let* ((buffer-name (or buffer-name vterm-buffer-name))
           (default-directory
            (if vterm-toggle-project-root
                (my/get-project-root)
              default-directory)))
      (if vterm-toggle-fullscreen-p
          (vterm buffer-name)
        (if (eq major-mode 'vterm-mode)
            (let ((display-buffer-alist nil))
              (vterm buffer-name))
          (vterm-other-window buffer-name)))))

  ;; Override vterm-toggle--project-root
  (defun vterm-toggle--project-root ()
    (my/get-project-root)))



(use-package direnv
  :after (exec-path-from-shell)
  :if (executable-find "direnv")
  :hook (after-init . direnv-mode)
  :init
  (setq direnv-show-paths-in-summary nil
        direnv-always-show-summary nil)

  :config
  (add-hook 'prog-mode-hook #'direnv--maybe-update-environment)
  (direnv-mode 1)
  (add-to-list 'warning-suppress-types '(direnv)))

(use-package envrc
  :defer
  :init (envrc-global-mode))




(defun pin-buffer ()
  "Toggle whether current window is dedicated to its buffer."
  (interactive)
  (set-window-dedicated-p (selected-window) (not (window-dedicated-p))))

(defun buffer-stats ()
  "Message info about buffer/point/region size/position/etc."
  (interactive)
  (message
   (concat "Point: line %d, col %d, pos %d\n"
           "Buffer: %d chars, %d lines"
           (when (region-active-p)
             (let* ((region-lines (count-lines (region-beginning) (region-end)))
                    (start-line (count-lines (point-min) (region-beginning)))
                    (end-line (1- (+ region-lines start-line)))
                    (start-col (save-excursion
                                 (set-window-point nil (region-beginning))
                                 (current-column)))
                    (end-col (save-excursion
                               (set-window-point nil (region-end))
                               (current-column))))
               (format "\nRegion: %d chars, %d lines, %d cols [%d:%d - %d:%d]"
                       (- (region-end) (region-beginning))
                       region-lines (- end-col start-col)
                       start-line start-col
                       end-line end-col))))
   (1+ (current-line)) (current-column) (point)
   (buffer-size) (count-lines (point-min) (point-max))))

(defun open-serial (device)
  "Run `serial-term' on DEVICE with auto baud rate."
  (interactive
   (list (read-file-name
          "Serial port: " "/dev/" "" t nil
          (lambda (file)
            (let* ((attr (file-attributes file 'string))
                   (type (string-to-char (file-attribute-modes attr)))
                   (group (file-attribute-group-id attr)))
              (and (= type ?c)
                   (string= group "dialout")))))))
  (serial-term device nil t))





(use-package server
  :defer 2
  :ensure f
  :commands (server-start server-running-p)
  :init (unless (server-running-p)
          (server-start)))
(unless (daemonp)
  (setq server-name (concat server-name (number-to-string (emacs-pid))))
  (server-start))

(use-package env
  :ensure nil
  :config
  (setenv "EMACS_SOCKET_NAME" (expand-file-name server-name server-socket-dir))
  (setenv "EDITOR" "emacsclient")
  (setenv "VISUAL" "emacsclient"))




(defun my/add-nix-envrc-file ()
  "If it doesn't already exist create a .envrc file containing 'use
    nix' in the current directory."
  (interactive)
  (let ((envrc (expand-file-name ".envrc")))
    (if (file-exists-p envrc)
        (message "Envrc file already exists")
      (write-region "use nix" nil envrc))))

(defun my/project-vterm ()
  "Open a `vterm' session in the project root of the current
    project.  Prompt if no project can be found."
  (interactive)
  (let ((default-directory (project-root (project-current t))))
    (vterm)))

(defun my/project-edit-dir-local-variable (mode variable value)
  "Edit directory-local variables in the root directory of the
    current project."
  (interactive
   (let (variable)
     (require 'files-x)
     (list
      (read-file-local-variable-mode)
      (setq variable (read-file-local-variable "Add or edit directory-local variable"))
      (read-file-local-variable-value variable))))
  (let ((default-directory (project-root (project-current t))))
    (modify-dir-local-variable mode variable value 'add-or-replace)))

(defun my/navigate-to-projects ()
  "Open a `dired' buffer in my personal project directory."
  (interactive)
  (dired "~/projects"))


(use-package project
  :config
  (fset 'project-prefix-map project-prefix-map)
  (setq project-switch-commands
        '((project-find-file "find file")
          (consult-ripgrep "search/grep" ?s)
          ((lambda ()
             (interactive)
             (magit-status (project-root (project-current t))))
           "git status"
           ?g)
          (project-dired "dired")
          (my/project-vterm "vterm" ?t)
          (project-switch-to-buffer "find buffer" ?b)
          (project-vc-dir "vc")))
  :bind (:map project-prefix-map
              ("t" . my/project-vterm)
              ("d" . project-dired)
              ("s" . consult-ripgrep)
              ("D" . my/project-edit-dir-local-variable)
              ("n" . my/navigate-to-projects)))

(use-package dired-subtree
  :ensure t
  :after dired
  :bind
  (:map dired-mode-map
        ([?\t] . dired-subtree-toggle)))
(use-package dired-hide-dotfiles
  :ensure t
  :bind
  (:map dired-mode-map
        ("." . dired-hide-dotfiles-mode))
  :hook
  (dired-mode . dired-hide-dotfiles-mode))

;;end of dired;;
(use-package circleci-api
  :ensure t)

(use-package forge
  :after magit
  :commands (forge-pull)
  :custom
  (forge-alist (("github.com" "api.github.com" "github.com" forge-github-repository)
                ("gitlab.com" "gitlab.com/api/v4" "gitlab.com" forge-gitlab-repository)

                ("git.sr.ht" nil "git.sr.ht" forge-srht-repository)))
  :config
  (progn
    (setq gitlab.com "xameer")
    )
  (advice-add 'magit :after (lambda (&rest _args)
                              (call-interactively #'forge-pull)
                              )))
(defcustom xameer-forge-root
  "https://gitlab.com/xameer"
  "Root of usual forge")

(defun my/visit-pull-request-url-gitlab ()
  "Visit the current branch's PR on Gitlab."
  (interactive)
  (browse-url
   (format "https://gitlab.com/%s/pull/new/%s"
           (replace-regexp-in-string
            "\\`.+gitlab\\.com:\\(.+\\)\\.git\\'" "\\1"
            (magit-get "remote"
                       (magit-get-push-remote)
                       "url"))
           (magit-get-current-branch))))

(eval-after-load 'magit
  '(define-key magit-mode-map "h"
               #'my/visit-pull-request-url-gitlab))






(defun my/visit-pull-request-url ()
  "Visit the current branch's PR on Github."
  (interactive)
  (browse-url
   (format "https://github.com/%s/pull/new/%s"
           (replace-regexp-in-string
            "\\`.+github\\.com:\\(.+\\)\\.git\\'" "\\1"
            (magit-get "remote"
                       (magit-get-push-remote)
                       "url"))
           (magit-get-current-branch))))


(when (fboundp 'magit-gh-pulls-mode)
  (eval-after-load 'magit
    '(define-key magit-mode-map "#gg"
                 #'my/load-gh-pulls-mode))

  (defun my/load-gh-pulls-mode ()
    "Start `magit-gh-pulls-mode' only after a manual request."
    (interactive)
    (require 'magit-gh-pulls)
    (add-hook 'magit-mode-hook #'turn-on-magit-gh-pulls)
    (magit-gh-pulls-mode 1)
    (magit-gh-pulls-reload)))


(defun my/add-PR-fetch ()
  "If refs/pull is not defined on a GH repo, define it."
  (let ((fetch-address
         "+refs/pull/*/head:refs/pull/origin/*")
        (magit-remotes
         (magit-get-all "remote" "origin" "fetch")))
    (unless (or (not magit-remotes)
                (member fetch-address magit-remotes))
      (when (string-match
             "github" (magit-get "remote" "origin" "url"))
        (magit-git-string
         "config" "--add" "remote.origin.fetch"
         fetch-address)))))

(add-hook 'magit-mode-hook #'my/add-PR-fetch)

;; misc ;;

(use-package password-store
  :ensure t)

;; browser ;;
(use-package ace-link
  :ensure t
  :config
  (ace-link-setup-default))
(cond
 ((string-equal system-type "windows-nt")
  (progn
    ))
 ((string-equal system-type "gnu/linux")
  (progn
    (use-package w3m
      :ensure t
      :init
      (setenv "PATH" (concat (getenv "PATH") ":/usr/local/bin"))
      (setq exec-path (append exec-path '("/usr/local/bin")))
      (autoload 'w3m-browse-url "w3m")
      (global-set-key "\C-xm" 'browse-url-at-point)
      (setq w3m-use-cookies t)
      (setq w3m-default-display-inline-images t)))))
;; (use-package w3m
;;  :bind (("C-x M-e" . tsa/transient-w3m)
;;    :map w3m-mode-map
;;    ("e" . tsa/transient-w3m)
;;    ("M-o" . ace-link-w3m))
;;     :demand w3m-load
;;     :custom
;;     (w3m-search-default-engine "duckduckgo")
;;     (w3m-quick-start nil)
;;     (w3m-display-mode 'plain)
;;     (w3m-use-title-buffer-name t))
(defun w3m-skip-in-google ()
  "For a Google Search, skip to the first result."
  (beginning-of-buffer)
  (search-forward-regexp "[0-9, ]+ results")
  (forward-line 2)
  (recenter-top-bottom 0))
(defun w3m-skip-in-stackoverflow ()
  (beginning-of-buffer)
  (search-forward-regexp "^   ")
  (forward-line -2)
  (recenter-top-bottom 0))
(defun w3m-hide-stuff (url)
  "Call screen cleaning functions for the W3M based on the URL."
  (interactive)
  (cond ((string-match "google\.com/search" url) (w3m-skip-in-google))
        ((string-match "stackoverflow.com" url) (w3m-skip-in-stackoverflow))
        ))

(use-package emms
  :config
  (require 'emms-setup)
  (require 'emms-mpris)
  (emms-all)
  (emms-default-players)
  (emms-mpris-enable)
  :custom
  (emms-browser-covers #'emms-browser-cache-thumbnail-async)
  :bind
  (("C-c w m b" . emms-browser)
   ("C-c w m e" . emms)
   ("C-c w m p" . emms-play-playlist )
   ("<XF86AudioPrev>" . emms-previous)
   ("<XF86AudioNext>" . emms-next)
   ("<XF86AudioPlay>" . emms-pause)))
(use-package counsel-dash
  :ensure t
  :after counsel eww
  :requires eww
  :bind
  ;; (:map mode-specific-map ("d i" . counsel-dash-install-docset)
  ;;                         ("d u" . counsel-dash-uninstall-docset))
  ;;                          (""))
  :config
  (add-hook 'python-mode-hook (lambda () (setq-local counsel-dash-docsets '("Python"))))
  :custom
  (counsel-dash-browser-func 'eww-browse-url))

(require 'org-web-tools)

(use-package eww
  :ensure-system-package gzip
  :if (and (not window-system)
           (not (string-equal
                 (getenv "TERM_PROGRAM")
                 "xterm"
                 )))
  :commands (eww-browse-url eww-reload)
  :config
  (add-hook 'eww-mode-hook (lambda ()
                             (add-hook 'text-scale-mode-hook (lambda (&rest _) (eww-reload t)) nil t)
                             (add-hook 'window-size-change-functions (lambda (&rest _) (eww-reload t)) nil t)))
  :init
  (setq browse-url-browser-function 'eww-browse-url))
(use-package tmux-pane
  :config
  (tmux-pane-mode)
  ;;:bind
  ;;(:map  )
  )
;; blog  & other libs ;;

(load-library "custom-runtime-env")

(use-package f
  :ensure t
  :demand t)

(use-package s
  :ensure t
  :demand t)

;; (use-package dired-x
;;   :ensure nil)
;;pta ;;
(load-library "ob")
(load-library "ob-haskell")

(use-package hledger-mode
  ;;:pin manual
  :after htmlize
  ;;:init (exec-path-from-shell-initialize)
  :mode ("\\.journal\\'" "\\.hledger\\'")
  :commands hledger-enable-reporting
  :preface
  (defun hledger/next-entry ()
    "Move to next entry and pulse."
    (interactive)
    (hledger-next-or-new-entry)
    (hledger-pulse-momentary-current-entry))

  (defface hledger-warning-face
    '((((background dark))
       :background "Red" :foreground "White")
      (((background light))
       :background "Red" :foreground "White")
      (t :inverse-video t))
    "Face for warning"
    :group 'hledger)

  (defun hledger/prev-entry ()
    "Move to last entry and pulse."
    (interactive)
    (hledger-backward-entry)
    (hledger-pulse-momentary-current-entry))

  :bind (("C-c j" . hledger-run-command)
         :map hledger-mode-map
         ("C-c e" . hledger-jentry)
         ("M-p" . hledger/prev-entry)
         ("M-n" . hledger/next-entry))
  :init
  (setq hledger-jfile
        (expand-file-name "~/miscellany/personal/finance/accounting.journal")
        hledger-email-secrets-file (expand-file-name "secrets.el"
                                                     emacs-assets-directory))
  (setq hledger-show-expanded-report nil)

  (when (boundp 'my-hledger-service-fetch-url)
    (setq hledger-service-fetch-url
          my-hledger-service-fetch-url))

  :config
  (add-hook 'hledger-view-mode-hook #'hl-line-mode)
  (add-hook 'hledger-view-mode-hook #'center-text-for-reading)

  (add-hook 'hledger-view-mode-hook
            (lambda ()
              (run-with-timer 1
                              nil
                              (lambda ()
                                (when (equal hledger-last-run-command
                                             "balancesheet")
                                  (highlight-regexp "^.*\\(savings\\|cash\\).*$")
                                  (highlight-regexp "^.*credit-card.*$"
                                                    'hledger-warning-face))))))

  (add-hook 'hledger-mode-hook
            (lambda ()
              (make-local-variable 'company-backends)
              (add-to-list 'company-backends 'hledger-company))))

(use-package hledger-input

  :bind (("C-c e" . hledger-capture)
         :map hledger-input-mode-map
         ("C-c C-b" . popup-balance-at-point))
  :preface
  (defun popup-balance-at-point ()
    "Show balance for account at point in a popup."
    (interactive)
    (if-let ((account (thing-at-point 'hledger-account)))
        (message (hledger-shell-command-to-string (format " balance -N %s "
                                                          account)))
      (message "No account at point")))

  :config
  (setq hledger-input-buffer-height 20)
  (add-hook 'hledger-input-post-commit-hook #'hledger-show-new-balances)
  (add-hook 'hledger-input-mode-hook #'auto-fill-mode)
  (add-hook 'hledger-input-mode-hook
            (lambda ()
              (make-local-variable 'company-idle-delay)
              (setq-local company-idle-delay 0.1))))

(use-package flymake-hledger
  :after (ledger-mode flymake)

  :hook (
         (ledger-mode . flymake-hledger-enable)
         )

  :custom
  (flymake-show-diagnostics-at-end-of-line t)  ; might require Emacs 30
  (flymake-suppress-zero-counters t)
  (flymake-hledger-checks '("accounts" "commodities" "balancednoautoconversion" "ordereddates")) ; "recentassertions" "payees" "tags" "uniqueleafnames" https://hledger.org/hledger.html#check
  )


;; auto typing
;;(global-set-key (kbd "C-k p") 'hippie-expand)
(setq hippie-expand-try-functions-list
      '(
        try-expand-dabbrev
        try-expand-dabbrev-all-buffers
        ;; try-expand-dabbrev-from-kill
        try-complete-lisp-symbol-partially
        try-complete-lisp-symbol
        try-complete-file-name-partially
        try-complete-file-name
        ;; try-expand-all-abbrevs
        ;; try-expand-list
        ;; try-expand-line
        ))
;; extracting docs from the code

;; Python


;; programming assistance
(use-package eglot-x
  :ensure rust-mode
  ;;(eglot-x-setup)
  )


(use-package ledger-mode
  :ensure
  :config
                                        ;(require 'flycheck-ledger)
  (add-to-list 'org-capture-templates '("l" "Ledger") t)
  (add-to-list 'org-capture-templates '("lb" "Bank" plain (file "~/Dropbox/org/ledger/journal.dat")
                                        "%(org-read-date) %^{Payee}\n\tExpenses:%^{Account}  %^{Ammount} UAH\n\tKredo" :empty-lines 1 :immediate-finish t))
  (add-to-list 'org-capture-templates ' ("lc" "Cash" plain (file "~/Dropbox/org/ledger/journal.dat")
                                         "%(org-read-date) * %^{Payee}\n\tExpenses:%^{Account}  %^{Amount} UAH\n\tCash" :empty-lines 1 :immediate-finish t))
  :bind
  :hook (ledger-mode . (lambda ()
                         (setq-local indent-line-function #'ledger-indent-line)
                         (setq-local indent-region-function 'ledger-post-align-postings)
                         ))
  :custom
  (ledger-reconcile-default-commodity nil)
  (ledger-reports
   '(("this month budget" "ledger budget expenses -p \"this month\" -X UAH")
     ("last-month-balance" "ledger [[ledger-mode-flags]] -f ~/Dropbox/org/ledger/ledger.dat --monthly bal ^expenses -X UAH -p \"last month\"")
     ("last-month-expenses" "ledger [[ledger-mode-flags]] -f ~/Dropbox/org/ledger/ledger.dat reg ^expenses -X UAH -p \"last month\" --monthly")
     ("bal" "%(binary) -f %(ledger-file) bal")
     ("reg" "%(binary) -f %(ledger-file) reg")
     ("payee" "%(binary) -f %(ledger-file) reg @%(payee)")
     ("account" "%(binary) -f %(ledger-file) reg %(account)")
     ))
  )



(use-package ob-shell :after org)
(use-package org-capture
  :bind ( :map mode-specific-map
          ("o c" . org-capture))

  )
;; (use-package emacs
;;   :init
;;   (unless (package-installed-p 'vc-use-package)
;;     (package-vc-install "https://github.com/slotThe/vc-use-package")))


(use-package jupyter
  ;;:defer t
  :ensure t
  ;; ensure wants exactly 1 arg
  ;; :after org
  :defer t
  :init
  (setq org-babel-default-header-args:jupyter-python '((:async . "yes")
                                                       (:session . "py")
                                                       (:kernel . "python3")
                                                       )
        )
  :commands
  (jupyter-run-server-repl
   jupyter-run-repl
   jupyter-server-list-kernels)
  )
(org-babel-do-load-languages
 'org-babel-load-languages
 '((emacs-lisp . t)
   (shell . t)
   (nix . t)
   (python . t)
   (jupyter . t)
   (haskell . t)
   ))


(use-package org-protocol
  :demand
  :config
  (add-to-list 'org-capture-templates
               '("j" "Protocol" entry (file "")
                 "* TODO %?[[%:link][%:description]] %U\n%i\n" :prepend t))
  (add-to-list 'org-capture-templates
               '("L" "Protocol Link" entry (file "")
                 "* TODO %?[[%:link][%:description]] %U\n" :prepend t)))
;; first get epkgs
(use-package org-download
  :after org
  :custom
  (org-download-screenshot-method "xclip -selection clipboard -t image/png -o > '%s'")
  :config
  (add-hook 'dired-mode-hook 'org-download-enable)
  :bind
  (:map org-mode-map
        (("s-Y" . org-download-screenshot)
         ("s-y" . org-download-yank))))


(use-package org-attach-screenshot
  :bind ("<f6> s" . org-attach-screenshot)
  :config (setq org-attach-screenshot-dirfunction
                (lambda ()
                  (progn (cl-assert (buffer-file-name))
                         (concat (file-name-sans-extension (buffer-file-name))
                                 "-att")))
                org-attach-screenshot-command-line "gnome-screenshot -a -f %f"))





(use-package xclip
  :config
  (setq xclip-program "wl-copy")
  (setq xclip-select-enable-clipboard t)
  (setq xclip-mode t)
  (setq xclip-method (quote wl-copy)))

(setq delete-by-moving-to-trash t)

(setq create-lockfiles nil)
(setq make-backup-files nil)

(setq custom-file (locate-user-emacs-file "custom.el"))
(when (file-exists-p custom-file) (load custom-file))

(set-default-coding-systems 'utf-8)
(setenv "LC_ALL" "C.UTF-8")

(fset 'yes-or-no-p 'y-or-n-p)

(when (display-graphic-p)
  (context-menu-mode))


(blink-cursor-mode -1)

(save-place-mode)

(savehist-mode)

(recentf-mode)

(global-auto-revert-mode)

(windmove-default-keybindings 'control)

(line-number-mode)
(column-number-mode)

(global-prettify-symbols-mode)

(show-paren-mode)

(server-start)
(setenv "EDITOR" "emacsclient")

(winner-mode)

(electric-pair-mode 1)

(toggle-truncate-lines -1)



(global-eldoc-mode)

(setq-default bidi-paragraph-direction 'left-to-right)
(setq-default bidi-inhibit-bpa t)
(global-so-long-mode)

(add-hook 'before-save-hook 'delete-trailing-whitespace)

(add-hook 'after-save-hook 'executable-make-buffer-file-executable-if-script-p)

;; add right init function to it

;;(add-hook 'prog-mode-hook 'flymake-mode)


(add-to-list 'ispell-skip-region-alist '("^```" . "```$"))

(defun unpropertize-kill-ring ()
  "Remove text properties for kill ring entries."
  (setq kill-ring (mapcar 'substring-no-properties kill-ring)))
(add-hook 'kill-emacs-hook 'unpropertize-kill-ring)




(use-package magit
  :config
  (transient-append-suffix 'magit-push "-F"
    '(1 "-m" "Create Merge Request" "--push-option=merge_request.create"))
  (global-set-key (kbd "C-x g") 'magit-status)
  (magit-auto-revert-mode))

(use-package simpleclip
  :if (display-graphic-p)
  :config
  (global-set-key (kbd "C-<insert>") 'simpleclip-copy)
  (global-set-key (kbd "M-<insert>") 'simpleclip-paste)
  (simpleclip-mode))

(defun wl-copy ()
  "Copy the current region to Wayland clipboard with wl-copy."
  (interactive)
  (when (use-region-p)
    (let ((p (make-process :name "wl-copy"
                           :command '("wl-copy")
                           :connection-type 'pipe))
          (s (buffer-substring-no-properties (region-beginning) (region-end))))
      (message "go %s" s)
      (process-send-string p s)
      (process-send-eof p))))

(unless (display-graphic-p)
  (global-set-key (kbd "C-<insert>") 'wl-copy))

(use-package corfu
  :bind
  (:map corfu-map ("SPC" . corfu-insert-separator))
  :init
  (global-corfu-mode))

(use-package corfu-terminal
  :after corfu
  :if (not (display-graphic-p))
  :init
  (corfu-terminal-mode +1))

(use-package cape
  :bind ("C-c p" . cape-prefix-map)
  :init
  ;;(add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-elisp-block)
  )

(setq completion-at-point-functions
      (list
       (cape-company-to-capf
        (apply-partially #'company--multi-backend-adapter
                         '(company-dabbrev company-elisp)))))
(use-package vertico
  :custom
  (vertico-count 20)
  :bind (:map vertico-map
              ("<prior>" . 'vertico-scroll-down)
              ("<next>" . 'vertico-scroll-up))
  :init
  (vertico-mode))

(use-package vertico-directory
  :after vertico
  :ensure nil
  :bind (:map vertico-map
              ("RET" . vertico-directory-enter)
              ("DEL" . vertico-directory-delete-char)
              ("M-DEL" . vertico-directory-delete-word))
  :hook (rfn-eshadow-update-overlay . vertico-directory-tidy))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion)))))

;; (use-package marginalia
;;   :config
;;   (marginalia-mode))
(require 'font-utils)
(require 'ucs-utils)
(require 'list-utils)
(require 'unicode-fonts)
(unicode-fonts-setup)
(use-package unicode-fonts
  :ensure t
  :config
  (unicode-fonts-setup))

;; if I am writing an agda or lagda , it means I have load hsShell from flake and agda2-mode is in the path
(add-to-list 'auto-mode-alist '("\\.lagda.md\\'" . agda2-mode))
(add-to-list 'auto-mode-alist '("\\.agda\\'" . agda2-mode))
(add-to-list 'auto-mode-alist '("\\.lhs\\'" . haskell-literate-mode))
;; if doesn't work then try , literate-haskell-mode
;; derived mode from haskell-mode
;; [built-in] -
(use-package align
  :bind ("M-[" . align)
  :config
  (add-to-list 'align-rules-list
               '(haskell-types
                 (regexp . "\\(\\s-+\\)\\(::\\|\u2237\\)\\s-+")
                 (modes quote (haskell-mode literate-haskell-mode))))
  (add-to-list 'align-rules-list
               '(haskell-assignment
                 (regexp . "\\(\\s-+\\)=\\s-+")
                 (modes quote (haskell-mode literate-haskell-mode))))
  (add-to-list 'align-rules-list
               '(haskell-arrows
                 (regexp . "\\(\\s-+\\)\\(->\\|\u2192\\)\\s-+")
                 (modes quote (haskell-mode literate-haskell-mode))))
  (add-to-list 'align-rules-list
               '(haskell-left-arrows
                 (regexp . "\\(\\s-+\\)\\(<-\\|\u2190\\)\\s-+")
                 (modes quote (haskell-mode literate-haskell-mode))))
  )


(use-package consult
  :custom
  (consult-preview-key nil)
  :bind
  ("M-l" . 'my-git-grep)
  :config
  (defun my-git-grep ()
    "Call consult-git-grep by forcing the match preview"
    (interactive)
    (let ((consult-preview-key 'any))
      (consult-git-grep)))
  (defun buffer-remote-p (buf)
    "Return t when BUF is remote."
    (if-let ((fp (buffer-file-name buf)))
        (file-remote-p fp)
      (if (string= (buffer-name buf) "*notmuch-hello*")
          t
        nil)))
  (setq consult-preview-excluded-buffers 'buffer-remote-p)
  )



(use-package embark
  :bind
  :config
  (keymap-set vertico-map "M-e"  'embark-export)
  (use-package embark-consult
    ;; :after (embark consult)
    ;; ;;:demand t
    ;; :hook
    ;; (embark-collect-mode . consult-preview-at-point-mode)
    ))

;; ssh


(defun find-agent ()
  (cl-first (split-string
             (shell-command-to-string
              (concat
               "ls -t1 "
               "$(find /tmp/ -uid $UID -path \\*ssh\\* -type s 2> /dev/null)"
               "|"
               "head -1")))))

(defun fix-agent ()
  (interactive)
  (let ((agent (find-agent)))
    (setenv "SSH_AUTH_SOCK" agent)
    (message agent)))





(use-package anzu
  :diminish
  :config
  (global-anzu-mode))

(use-package avy
  :bind
  (("M-g d" . avy-goto-char-timer)
   ("M-g l" . avy-goto-line)))

(use-package format-all)

(use-package reformatter
  :config
  (reformatter-define deno-format-html
    :program "deno"
    :args `("fmt" "--ext" "html" "-"))
  (reformatter-define deno-format
    :program "deno"
    :args `("fmt" "--ext" ,(if buffer-file-name (file-name-extension buffer-file-name) "js") "-"))
  (defun reformatter-disable ()
    "Helper to remove any auto formatter."
    (interactive)
    (mapc (lambda (m)
            (message "removing %s" (symbol-name m))
            (funcall m -1))
          (seq-filter
           (lambda (m) (string-suffix-p "-format-on-save-mode" (symbol-name m)))
           local-minor-modes)))
  )

(progn
  (setq uniquify-ignore-buffers-re "^\\*") ; don't muck with special buffers
  (setq uniquify-buffer-name-style 'forward)
  (setq uniquify-separator "/"))

(use-package wgrep)

;; Emacs finishes setting up some of the faces when it makes the frame, at least for client frames, which is after it has loaded the init file (but, of course, before you can call load-theme interactively).
;; (use-package solarized-theme
;;   :if (display-graphic-p)
;;   :config
;;   (global-set-key (kbd "C-+") 'text-scale-increase)
;;   (global-set-key (kbd "C--") 'text-scale-decrease)
;;   (load-theme 'solarized-dark-high-contrast t))

(use-package whitespace
  :diminish (whitespace-mode)
  :custom
  (whitespace-style '(face trailing tabs empty space-after-tab space-before-tab tab-mark))
  :config
  (add-hook 'prog-mode-hook 'whitespace-mode))

(use-package subword
  :diminish subword-mode)

(use-package rainbow-delimiters
  :config
  (add-hook 'prog-mode-hook 'rainbow-delimiters-mode))

(use-package shr
  :defer t
  :config
  (setq shr-width 120)
  (setq shr-external-browser 'eww-browse-url)
  (setq shr-color-visible-luminance-min 80))

(use-package all-the-icons
  :if (display-graphic-p))
;;
(use-package diff-hl
  :ensure t
  :defer t
  :after magit
  :hook
  (prog-mode . diff-hl-mode)
  (org-mode . diff-hl-mode)
  (dired-mode . diff-hl-dired-mode)
  (magit-post-refresh . diff-hl-magit-post-refresh))

(use-package dired-quick-sort
  :config
  (dired-quick-sort-setup))

(use-package multiple-cursors
  :bind
  (("C->" . 'mc/mark-next-like-this)
   ("C-<" . 'mc/mark-previous-like-this)))


;; (use-package tempel
;;   ("M-*" . tempel-insert)
;;   ;; no templates for elisp mode
;;            :init
;;   (defun tempel-setup-capf ()
;;     (setq-local completion-at-point-functions
;;                 (cons #'tempel-expand
;;                       completion-at-point-functions)))
;;   (add-hook 'conf-mode-hook 'tempel-setup-capf)
;;   (add-hook 'prog-mode-hook 'tempel-setup-capf)
;;   (add-hook 'text-mode-hook 'tempel-setup-capf)

;;          )
(use-package term
  :config
  (setq explicit-shell-file-name "bash")
  ;;(setq explicit-zsh-args '())
  (setq term-prompt-regexp "^[^#$%>\n]*[#$%>] *"))
(use-package toggle-term
  :bind (("M-o f" . toggle-term-find)
         ("M-o t" . toggle-term-term)
         ("M-o v" . toggle-term-vterm)
         ;;("M-o a" . toggle-term-eat)
         ("M-o s" . toggle-term-shell)
         ("M-o e" . toggle-term-eshell)
         ("M-o i" . toggle-term-ielm)
         ("M-o o" . toggle-term-toggle))
  :config
  (setq toggle-term-size 25)
  (setq toggle-term-switch-upon-toggle t))

(use-package xterm-color
  :config
  (setq comint-output-filter-functions
        (remove 'ansi-color-process-output comint-output-filter-functions))

  (add-hook 'shell-mode-hook
            (lambda () (add-hook 'comint-preoutput-filter-functions
                                 'xterm-color-filter nil t))))
(setq compilation-environment '("TERM=xterm-256color"))
(use-package shell
  :ensure nil
  :custom
  (explicit-shell-file-name (executable-find "zsh") "Default inferior shell."))
;; yaml
;; whitespace cleanup can conflict with other people's IDEs, so don't do it
(add-hook 'yaml-mode-hook
          (lambda ()
            (make-variable-buffer-local 'prelude-clean-whitespace-on-save)
            (setq prelude-clean-whitespace-on-save nil)
            (setq yaml-imenu-generic-expression
                  '((nil  "^\\(:?[0-9a-zA-Z_-]+\\):" 1)))
            ))
;;  Jump between section beginning&end, supported by evil-matchit
(require 'whitespace-cleanup-mode)
(use-package flycheck-yamllint
  :ensure t
  :defer t
  :init
  (progn
    (eval-after-load 'flycheck
      '(add-hook 'flycheck-mode-hook 'flycheck-yamllint-setup))))
(use-package yaml
  :custom
  (yaml-indent-offset 4)
  (yaml-indent 4))

(use-package yaml-mode
  :mode
  ("\\.yamllint\\'" . yaml-mode)
  ("\\.style\\'"    . yaml-mode)
  ("/.clangd\\'"    . yaml-mode)
  :config
  ;; (setq yaml-imenu-generic-expression
  ;;       '((nil  "^\\(:?[0-9a-zA-Z_-]+\\):" 1)))
  (reformatter-define yamlfmt-format
    :program "yamlfmt"
    :args '("-")))
(use-package yaml-pro
  :hook
  (yaml-mode . yaml-pro-mode))
(use-package cwl-mode
  :ensure nil)

(use-package flycheck-yamllint
  :ensure t
  :defer t
  :init
  (progn
    (eval-after-load 'flycheck
      '(add-hook 'flycheck-mode-hook 'flycheck-yamllint-setup))))
;; k8s
(use-package terraform-mode
  :ensure t
  :defer t
  ;; :mode-hydra
  ;; ((:title (concat (nerd-icons-icon-for-buffer) " Terraform Commands"))
  ;;  ("Format"
  ;;   (("f" terraform-format-buffer))))
  )

(defun my/k8s-apply ()
  "Apply current yaml file to the current kubernetes context."
  (interactive)
  (let ((default-directory (file-name-directory buffer-file-name)))
    (compile (format "kubectl apply -f %s" buffer-file-name))))

(defun my/k8s-delete ()
  "Delete current yaml file to the current kubernetes context."
  (interactive)
  (let ((default-directory (file-name-directory buffer-file-name)))
    (compile (format "kubectl delete -f %s" buffer-file-name))))

;; (setq-default eglot-workspace-configuration
;;               '(:yaml ( :format (:enable t)
;;                         :validate t
;;                         :hover t
;;                         :completion t
;;                         ;; :schemas (https://raw.githubusercontent.com/my-user/my-project/project.schema.yml ["project.yml"]
;;                         ;;                                                                                   https://json.schemastore.org/yamllint.json ["/*.yml"])
;;                         :schemaStore (:enable t))
;;                       ;; here other language server configurations
;;                       ))
(use-package outline-indent
  :ensure t
  :defer t
  :commands outline-indent-minor-mode
  ;; :custom
  ;; (outline-indent-ellipsis " \u25bc")
  )
;; haskell
(require 'eglot)
;;(setq ghc-location "/etc/profiles/per-user/xameer/bin/ghc") ;; change as necessary
;; search within GHC compiler code
(defun rgrep-ghc (regexp)
  (interactive (list (progn (grep-compute-defaults) (grep-read-regexp))))
  (rgrep regexp "*hs" (concat ghc-location "/compiler/")))
(global-set-key (kbd "M-c") 'rgrep-ghc)
(defun compile-ghc ()
  (interactive)
  (save-some-buffers (not compilation-ask-about-save)
                     (if (boundp 'compilation-save-buffers-predicate) ;; since Emacs 24.1(?)
                         compilation-save-buffers-predicate))
  (let ((compile-command
         (concat "EXTRA_HC_OPTS=-ferror-spans "
                 (if (boundp 'ghc-compile)
                     (concat "cd " ghc-location "; " ghc-compile)
                   (concat "cd " ghc-location "/ghc; make 2")))))
    (compilation-start compile-command 'haskell-compilation-mode))
  (set-buffer "*haskell-compilation*")
  (setq default-directory ghc-location))
(defvar ghc-repo-url "https://gitlab.haskell.org/ghc/ghc/")

(defun open-issue-at-point ()
  (interactive)
  (browse-url (concat ghc-repo-url "-/issues/" (number-to-string (number-at-point)))))

(defun open-MR-at-point ()
  (interactive)
  (browse-url (concat ghc-repo-url "-/merge_requests/" (number-to-string (number-at-point)))))

(defun open-GHC-style-note-at-point ()
  "Ripgrep a GHC style note at point."
  (interactive)
  (let* ((title-in-bracket (prin1-to-string (sexp-at-point)))
         (title-in-bracket-length (length title-in-bracket))
         (title (substring title-in-bracket 1 (- title-in-bracket-length 1))))
    (open-GHC-style-note title)))

(defun open-GHC-style-note (note-str)
  "Open GHC style a GHC style note"
  (interactive "MNote name: ")
  (let* ((pattern (format "Note \\[%s\\]\n~+" (regexp-quote note-str)))
         (default-directory (project-root (project-current)))
         (cmd (format "rg -nS --no-heading --multiline -e \"%s\"" pattern))
         (output (shell-command-to-string cmd)))
    (if (string-match "^\\([^:\n]+\\):\\([0-9]+\\):" output)
        (let ((file (match-string 1 output))
              (line (string-to-number (match-string 2 output))))
          (find-file (expand-file-name file default-directory))
          (goto-char (point-min))
          (forward-line (1- line))
          (recenter-top-bottom))
      (message (format "No note found with title: %s" note-str)))))
(org-link-set-parameters
 "mr"
 :follow
 (lambda (url arg)
   (browse-url (concat  "https://gitlab.haskell.org/ghc/ghc/-/merge_requests/" url) arg)))

(org-link-set-parameters
 "t"
 :follow
 (lambda (url arg)
   (browse-url (concat  "https://gitlab.haskell.org/ghc/ghc/-/issues/" url) arg)))
(require 'hindent)
(require 'flycheck-haskell)
;; (let ((my-ghcup-path (expand-file-name "~/.ghcup/bin")))
;;   (setenv "PATH" (concat my-ghcup-path ":" (getenv "PATH")))
;;   (add-to-list 'exec-path my-ghcup-path))
(add-hook 'haskell-mode-hook #'hindent-mode)
(add-hook 'haskell-mode-hook #'flycheck-haskell-setup)
(require 'ac-haskell-process) ; if not installed via package.el
(add-hook 'interactive-haskell-mode-hook 'ac-haskell-process-setup)
(add-hook 'haskell-interactive-mode-hook 'ac-haskell-process-setup)
(eval-after-load "auto-complete"
  '(add-to-list 'ac-modes 'haskell-interactive-mode))

(defun my-haskell-mode-hook ()
  "hs-lint binding, plus autocompletion and paredit."
  (local-set-key "\C-cl" 'hs-lint)
  (setq ac-sources
        (append '(ac-source-yasnippet
                  ac-source-abbrev
                  ac-source-words-in-buffer
                  my/ac-source-haskell)
                ac-sources))
  (dolist (x '(haskell literate-haskell))
    (add-hook
     (intern (concat (symbol-name x)
                     "-mode-hook"))
     ;;'turn-on-paredit
     )))
(require 'company-ghci)
(require 'company-quickhelp)
(push 'company-ghci company-backends)
(add-hook 'haskell-mode-hook 'company-mode)
(add-hook 'python-mode-hook 'company-mode)
(add-hook 'rust-mode-hook 'company-mode)
;;; To get completions in the REPL
(add-hook 'haskell-interactive-mode-hook 'company-mode)
(use-package nix-haskell-mode
  :hook (haskell-mode . nix-haskell-mode))
(use-package haskell-mode
  :config
  (setq-default haskell-process-type 'auto)
  (add-hook 'haskell-mode-hook 'haskell-auto-insert-module-template)
  ;;(add-hook 'haskell-mode-hook 'my-haskell-mode-hook)
  (reformatter-define fourmolu-format
    :program "fourmolu"
    :args `("--stdin-input-file" ,buffer-file-name))
  (add-hook 'haskell-mode-hook 'fourmolu-format-on-save-mode)

  (require 'haskell-interactive-mode)
  (add-hook 'haskell-mode-hook 'interactive-haskell-mode)
  (define-key haskell-mode-map (kbd "C-c C-t") 'haskell-mode-show-type-at)
  (define-key haskell-mode-map (kbd "C-c C-l") 'haskell-process-load-file)
  ;; '(progn
  ;;    (require 'flymake)
  ;;    (push '("\\.l?hs\\'" flymake-haskell-init) flymake-allowed-file-name-masks)
  ;;    (add-hook 'haskell-mode-hook 'flymake-haskell-enable)
  ;;    (add-hook 'haskell-mode-hook 'my-haskell-mode-hook) )
  (setq
   haskell-process-suggest-remove-import-lines t
   haskell-process-auto-import-loaded-modules t
   haskell-process-log t))

(require 'hs-lint)    ;; https://gist.github.com/1241059
(require 'haskell-ac) ;; https://gist.github.com/1241063


(use-package rust-mode
  :config
  (setq rust-format-on-save t)
  )

;; (use-package dhall-mode
;;   :mode "\\.dhall\\'"
;;   :config
;;   (setq
;;    dhall-format-arguments (\` ("--ascii"))
;;    dhall-use-header-line nil))

;; (use-package gleam-mode
;;   :config
;;   (add-to-list 'eglot-server-programs '(gleam-mode "gleam" "lsp"))
;;   (add-to-list 'auto-mode-alist '("\\.gleam$" . gleam-mode)))

(use-package json-mode)

(add-to-list 'auto-mode-alist '("\\.mjs\\'" . javascript-mode))

;;; nix
;; no langtool
;; (defun xam/org-mode-hook ()
;;   ;; Check grammar with langtool before save
;;   (add-hook 'before-save-hook 'langtool-check-buffer nil 'local))

;; (add-hook 'org-mode-hook 'xam/org-mode-hook)

(use-package org
  :hook ((org-babel-after-execute . org-redisplay-inline-images))

  :bind
  ("C-c a" . org-agenda)
  ( :map org-mode-map
    ("C-c l" . org-store-link))
  :custom-face
  (org-block ((t (:extend t))))
  (org-block-begin-line
   ((t ( :slant unspecified
         :weight normal
         :background unspecified
         :inherit (org-block shadow)
         :extend t))))
  (org-block-end-line
   ((t ( :slant unspecified
         :weight normal
         :background unspecified
         :inherit org-block-begin-line
         :extend t))))
  (org-drawer ((t (:foreground unspecified :inherit shadow))))
  :custom
  ;; for tumblog
  (org-agenda-files my/org-agenda-files)
  (org-log-done 'time)
  (org-log-reschedule 'time)
  (org-log-into-drawer t)
  (org-startup-indented t)
  (org-startup-truncated nil)
  (org-todo-keywords my/todo-keywords)
  (org-id-track-globally t)
  (org-id-link-to-org-use-id 'create-if-interactive-and-no-custom-id)
  (org-id-locations-file my/org-id-locations-file)
  (org-id-locations-file-relative t)
  ;; end of  for tumblog
  (org-tags-column -120)
  (org-startup-folded 'content)
  (org-highlight-latex-and-related '(latex))
  (org-preview-latex-default-process 'dvisvgm)
  (org-src-fontify-natively t)
  (org-preview-latex-image-directory ".ltximg/")
  (org-confirm-babel-evaluate nil)
  (org-log-done 'time)
  (org-image-actual-width nil)
  (org-edit-src-content-indentation 0)
  (org-src-preserve-indentation t)
  :config
  (require 'org-mouse)
  (setq org-id-link-to-org-use-id t)
  (setq-default org-directory "~/org/")

  (setq org-log-done 'time)

  (setq org-startup-with-inline-images t)

  (setq org-support-shift-select nil)

  (setq org-ellipsis "⤵")

  (setq org-use-fast-todo-selection t)

  (require 'org-capture)
  (global-set-key (kbd "C-c c") 'org-capture)
  (setq-default
   org-refile-targets '((org-agenda-files :maxlevel . 1))
   org-refile-use-outline-path t
   org-outline-path-complete-in-steps nil
   )

  (require 'org-agenda)
  (setq-default
   org-agenda-start-on-weekday nil
   org-agenda-dim-blocked-tasks nil
   org-agenda-compact-blocks t
   )
  (defun org-babel-edit-prep:emacs-lisp (_)
    "Setup Emacs Lisp buffer for Org Babel."
    (setq lexical-binding t))
  (unless (version<= org-version "9.1.9")
    (add-to-list 'org-modules 'org-tempo)))

;; Configure Tempel
(use-package tempel
  ;; Require trigger prefix before template name when completing.
  ;; :custom
  ;; (tempel-trigger-prefix "<")

  :bind (("M-+" . tempel-complete) ;; Alternative tempel-expand
         ("M-*" . tempel-insert))

  :init

  ;; Setup completion at point
  (defun tempel-setup-capf ()
    ;; Add the Tempel Capf to `completion-at-point-functions'.
    ;; `tempel-expand' only triggers on exact matches. Alternatively use
    ;; `tempel-complete' if you want to see all matches, but then you
    ;; should also configure `tempel-trigger-prefix', such that Tempel
    ;; does not trigger too often when you don't expect it. NOTE: We add
    ;; `tempel-expand' *before* the main programming mode Capf, such
    ;; that it will be tried first.
    (setq-local completion-at-point-functions
                (cons #'tempel-expand
                      completion-at-point-functions)))

  (add-hook 'conf-mode-hook 'tempel-setup-capf)
  (add-hook 'prog-mode-hook 'tempel-setup-capf)
  (add-hook 'text-mode-hook 'tempel-setup-capf)

  ;; Optionally make the Tempel templates available to Abbrev,
  ;; either locally or globally. `expand-abbrev' is bound to C-x '.
  ;; (add-hook 'prog-mode-hook #'tempel-abbrev-mode)
  ;; (global-tempel-abbrev-mode)
  )

;; Optional: Add tempel-collection.
;; The package is young and doesn't have comprehensive coverage.
(use-package tempel-collection
  :ensure t
  :after tempel
  )

(use-package writegood-mode
  :ensure t
  :config
  (require 'writegood-mode)
  ;;(global-set-key "\C-cg" 'writegood-mode)
  (writegood-weasels-turn-on)
  (writegood-passive-voice-turn-on)
  (writegood-duplicates-turn-on)
  (add-hook 'text-mode-hook 'writegood-mode))

(require 'ox-pandoc)
(use-package edit-indirect :ensure t :defer)
(add-hook 'markdown-mode-hook 'pandoc-mode)
(use-package markdown-mode
  :init
  (add-hook #'markdown-mode-hook 'eglot-ensure)
  :mode (("README\\.md\\'" . gfm-mode)
         ("\\.md\\'" . markdown-mode)
         ("\\.markdown\\'" . markdown-mode))
  :hook (markdown-mode . lsp)
  (markdown-mode . nb/markdown-unhighlight)
  :config
  (require 'lsp-marksman)
  (add-to-list 'eglot-server-programs
               '( markdown-mode . ( "harper-ls"  "-s" )))

  (add-to-list 'auto-mode-alist '("\\.text\\'" . markdown-mode))
  (add-to-list 'auto-mode-alist '("\\.markdown\\'" . markdown-mode))
  (add-to-list 'auto-mode-alist '("\\.md\\'" . markdown-mode))
  ;;(setq markdown-fontify-code-blocks-natively t)
  (defvar nb/current-line '(0 . 0)
    "(start . end) of current line in current buffer")
  (make-variable-buffer-local 'nb/current-line)
  (defun nb/unhide-current-line (limit)
    "Font-lock function"
    (let ((start (max (point) (car nb/current-line)))
          (end (min limit (cdr nb/current-line))))
      (when (< start end)
        (remove-text-properties start end
                                '(invisible t display "" composition ""))
        (goto-char limit)
        t)))

  (defun nb/refontify-on-linemove ()
    "Post-command-hook"
    (let* ((start (line-beginning-position))
           (end (line-beginning-position 2))
           (needs-update (not (equal start (car nb/current-line)))))
      (setq nb/current-line (cons start end))
      (when needs-update
        (font-lock-fontify-block 3))))
  ;; logger error
  ;;'(text-mode . ("ltex-ls"))

  (defun nb/markdown-unhighlight ()
    "Enable markdown concealling"
    (interactive)
    (markdown-toggle-markup-hiding 'toggle)
    (font-lock-add-keywords nil '((nb/unhide-current-line)) t)
    (add-hook 'post-command-hook #'nb/refontify-on-linemove nil t))
  :custom-face
  (markdown-header-delimiter-face ((t (:foreground "#616161" :height 0.9))))
  (markdown-header-face-1 ((t (:height 1.6  :foreground "#A3BE8C" :weight extra-bold :inherit markdown-header-face))))
  (markdown-header-face-2 ((t (:height 1.4  :foreground "#EBCB8B" :weight extra-bold :inherit markdown-header-face))))
  (markdown-header-face-3 ((t (:height 1.2  :foreground "#D08770" :weight extra-bold :inherit markdown-header-face))))
  (markdown-header-face-4 ((t (:height 1.15 :foreground "#BF616A" :weight bold :inherit markdown-header-face))))
  (markdown-header-face-5 ((t (:height 1.1  :foreground "#b48ead" :weight bold :inherit markdown-header-face))))
  (markdown-header-face-6 ((t (:height 1.05 :foreground "#5e81ac" :weight semi-bold :inherit markdown-header-face))))
  :hook
  (markdown-mode . abbrev-mode)
  :bind (:map markdown-mode-map
              ("M-p" . 'backward-paragraph)
              ("M-n" . 'forward-paragraph)))

;; (add-hook 'text-mode-hook 'turn-on-auto-fill)
;; (setq-default fill-column 80)
;; (setq colon-double-space nil
;;       adaptive-fill-mode t)

(use-package text-mode
  :ensure nil
  :mode "\\`\\(README\\|CHANGELOG\\|COPYING\\|LICENSE\\)\\'"
  :hook
  ((text-mode . turn-on-auto-fill)
   (prog-mode . (lambda () (setq-local sentence-end-double-space t))))
  :config
  (setq sentence-end-double-space nil)
  (setq sentence-end-without-period nil)
  (setq colon-double-space nil)
  (setq use-hard-newlines nil)
  (setq adaptive-fill-mode t))

;; (use-package purescript-mode
;;   :config
;;   (use-package psci)
;;   (add-hook 'purescript-mode-hook 'inferior-psci-mode))

;; (use-package rescript-mode)

;; (use-package dash
;;   :config
;;   (global-dash-fontify-mode))
;; FIXME
;; (lsp-register-client
;;  (make-lsp-client
;;   :new-connection (lsp-stdio-connection
;;                    (defun my/static-ls-launch-command ()
;;                      (list "static-ls") ;; Specify path to static-ls binary instead if you don't have it installed globally
;;                      ))
;;   :major-modes '(haskell-mode haskell-ts-mode)
;;   :server-id 'static-ls-haskell
;;   :language-id "haskell"))
(use-package nix-haskell-mode
  :hook (haskell-mode . nix-haskell-mode))
(require 'haskell-snippets)
(use-package go-mode
  :config
  (add-hook 'before-save-hook #'gofmt-before-save))


;; window purpose
;; python mode
(use-package window-purpose
  :config
  (progn
    (purpose-mode)

    ;; some context to Purpose
    (add-to-list 'purpose-user-mode-purposes '(python . py))
    (add-to-list 'purpose-user-mode-purposes '(rust . rs))
    (add-to-list 'purpose-user-mode-purposes '(haskell . hs))
    (add-to-list 'purpose-user-mode-purposes '(markdown . md))
    (add-to-list 'purpose-user-regexp-purposes '("^\\*magit\\*" . magit))
    (add-to-list 'purpose-user-mode-purposes '("^\\*shell\\*$" . shell))
    ;; make magit buffers frame-aware
    (add-to-list 'display-buffer-alist
                 `("\\*magit*"
                   nil
                   (reusable-frames . t)))

    (purpose-compile-user-configuration)))

(use-package lsp-jedi
  :ensure t)
(require 'jedi)
(add-hook 'python-mode-hook 'jedi:setup)
(setq jedi:complete-on-dot t)                 ; optional
(require 'epc)
(require 'deferred)
(require 'company-jedi)
(require 'python-environment)
;; (use-package epc
;;   :defer t)
;; purpose mode

(defun my/python-mode-hook ()
  (add-to-list 'company-backends 'company-jedi))
(use-package outline-indent
  :ensure t
  :commands (outline-indent-minor-mode
             outline-indent-insert-heading)
  :hook ((yaml-mode . outline-indent-minor-mode)
         (yaml-ts-mode . outline-indent-minor-mode)
         (python-mode . outline-indent-minor-mode)
         (python-ts-mode . outline-indent-minor-mode))
  :custom
  (outline-indent-ellipsis " \u25bc "))
;;(add-hook 'python-mode-hook 'my/python-mode-hook)
(use-package pylint
  :ensure t)
(use-package python
  :after pylint
  :ensure t
  :mode ("\\.py\\'" . python-mode)
  :config
  (add-hook 'python-mode-hook 'format-all-mode)
  (setq python-shell-interpreter "python3"))
(use-package flycheck
  :ensure t)
(setq org-babel-python-command "python3")
(require 'ob-python)
(use-package ob-python
  :after org
  :commands (org-babel-execute:python))

(use-package web-mode
  :ensure t
  :config
  (add-to-list 'auto-mode-alist '("\\.html$" . web-mode))
  (add-to-list 'auto-mode-alist '("\\.html?\\'" . web-mode))
  (setq web-mode-ac-sources-alist
        '(("css" . (ac-source-css-property))
          ("html" . (ac-source-words-in-buffer ac-source-abbrev))))
  (setq web-mode-enable-auto-closing t)
  (setq web-mode-enable-auto-quoting t)
  )
(add-to-list 'org-src-lang-modes '("html" . html)
             )
(font-lock-add-keywords 'org-mode
                        '(("\\(src_\\)\\([^[{]+\\)\\(\\[:.*\\]\\){\\([^}]*\\)}"
                           (1 '(:foreground "black" :weight 'normal :height 10)) ; src_ part
                           (2 '(:foreground "cyan" :weight 'bold :height 75 :underline "red")) ; "lang" part.
                           (3 '(:foreground "#555555" :height 70)) ; [:header arguments] part.
                           (4 'org-code) ; "code..." part.
                           )))


;;; scratch

(defun generate-scratch-buffer ()
  "Create and switch to a temporary scratch buffer with a random
    name."
  (interactive)
  (switch-to-buffer (make-temp-name "scratch-")))
(defun move-file ()
  "Write this file to a new location, and delete the old one."
  (interactive)
  (let ((old-location (buffer-file-name)))
    (call-interactively #'write-file)
    (when old-location
      (delete-file old-location))))

(defun project-switch-magit (dir)
  (interactive (list (funcall project-prompter)))
  (magit-status dir))

(progn
  (setq mode-line-right-align-edge 'right-margin)
  (setq-default mode-line-format
                '("%e" mode-line-front-space
                  (:propertize ("" mode-line-mule-info mode-line-client mode-line-modified mode-line-remote) display (min-width (5.0)))
                  mode-line-frame-identification
                  mode-line-buffer-identification
                  "   "
                  mode-line-position
                  (vc-mode vc-mode)
                  "  "
                  mode-line-modes
                  mode-line-misc-info
                  ))
  (setq-default display-time-format "%Y-%m-%d %a %H:%M")
  (display-time-mode)
  )

(when (display-graphic-p)
  (defun read-unicode-char (c1 c2 c3 c4 _trailing_space_ignored)
    "Convert unicode input C1 C2 C3 C4 to the corresponding insert char call."
    (interactive "c\nc\nc\nc\nc")
    (insert-char (string-to-number (format "%c%c%c%c" c1 c2 c3 c4) 16)))
  (define-key global-map (kbd "C-S-u") 'read-unicode-char))


(defun get-newest-file-from-dir  (path)
  "Return the latest file in PATH."
  (car (directory-files path 'full nil #'file-newer-than-file-p)))

(defun insert-screenshot-markdown (name)
  "Move the latest screenshot and insert markdown link with NAME."
  (interactive "Mname: ")
  (let* ((infile (expand-file-name (get-newest-file-from-dir "~/Pictures/Screenshots")))
         (outdir (concat (file-name-directory (buffer-file-name)) "/media"))
         (outfile (expand-file-name (concat name ".png") outdir)))
    (unless (file-directory-p outdir)
      (make-directory outdir t))
    (message "copy-screenshot-markdown %s %s" infile outfile)
    (rename-file infile outfile)
    (insert (concat "![" name "](media/" (file-name-nondirectory outfile) ")"))
    (newline)
    (newline)))

(defun base64-encode-region-no-break ()
  (interactive)
  (base64-encode-region (mark) (point) t))

(defun show-file-name ()
  "Show the full path file name in the minibuffer."
  (interactive)
  (message (buffer-file-name)))

(defun start-hls (_mode)
  "Start HLS by trying to wrap in nix develop"
  (cond ((file-exists-p "flake.nix")
         (progn
           (message "Running HLS with flake")
           (list "nix" "develop" "--command" "haskell-language-server-wrapper" "--lsp")
           ))
        (t (progn
             (message "Running HLS from host")
             (list "haskell-language-server-wrapper" "--lsp")))
        ))

(defun start-rust-analyzer (_mode)
  "Start rust-analyzer by trying to wrap in nix develop"
  (cond ((file-exists-p "flake.nix")
         (progn
           (message "Running rust-analyzer with flake")
           (list "nix" "develop" "--command" "rust-analyzer")
           ))
        (t (progn
             (message "Running rust-analyzer from host")
             (list "rust-analyzer")))
        ))

(use-package micromamba
  :ensure nil
  )
(use-package lsp-metals
  :ensure t
  :custom
  ;;(lsp-metals-server-args '())
  (lsp-metals-enable-semantic-highlighting t)
  :hook (scala-mode . lsp))

(use-package eglot
  :ensure t
  :defer t
  :hook ((python-mode . eglot-ensure)
         (rust-mode . eglot-ensure)
         (haskell-mode . eglot-ensure))
  :config
  (add-to-list 'eglot-server-programs '(haskell-mode . start-hls))
  (add-to-list 'eglot-server-programs '(rust-ts-mode . start-rust-analyzer))
  (add-to-list 'eglot-server-programs
               '(rust-mode . ("rust-analyzer"
                              :initializationOptions
                              (:procMacro (:enable t)
                                          :cargo (:buildScripts (:enable t)
                                                                :features "all")))))
  (add-to-list 'eglot-server-programs
               `(python-mode . ,(eglot-alternatives '(("pyright-langserver" "--stdio")
                                                      "jedi-language-server"
                                                      "pylsp")))))

;;
;;strings enclosed in double quotes are read literally, while single quotes are used for quoting expressions,
;;meaning they do not evaluate the expression that follows. Backticks are used for quasi-quoting, allowing
;;for selective evaluation of parts of the expression within the backtick
;;
(with-eval-after-load "lsp-rust"
  (lsp-register-client
   (make-lsp-client
    :new-connection (lsp-stdio-connection
                     (lambda ()
                       `(,(or (executable-find
                               (cl-first lsp-rust-analyzer-server-command))
                              (lsp-package-path 'rust-analyzer)
                              "rust-analyzer")
                         ,@(cl-rest lsp-rust-analyzer-server-args))))
    :remote? t
    :major-modes '(rust-mode)
    :initialization-options 'lsp-rust-analyzer--make-init-options
    :notification-handlers (ht<-alist lsp-rust-notification-handlers)
    :action-handlers (ht ("rust-analyzer.runSingle" #'lsp-rust--analyzer-run-single))
    :library-folders-fn (lambda (_workspace) lsp-rust-library-directories)
    :after-open-fn (lambda ()
                     (when lsp-rust-analyzer-server-display-inlay-hints
                       (lsp-rust-analyzer-inlay-hints-mode)))
    :ignore-messages nil
    :server-id 'rust-analyzer-remote)))
;;; eglot servers
;; (add-to-list 'eglot-server-programs '(haskell-mode . start-hls))
;; (add-to-list 'eglot-server-programs '(rust-mode . start-rust-analyzer))
;; (add-to-list 'eglot-server-programs '(rust-ts-mode . start-rust-analyzer))
;; (add-to-list 'eglot-server-programs
;;              `(python-mode
;;                . ,(eglot-alternatives '(("pyright-langserver" "--stdio")
;;                                         "jedi-language-server"
;;                                         "pylsp"))))
;; ((rust-mode
;;   .((eglot-workspace-configuration
;;      . (:rust-analyzer
;;         ( :check ( :invocationLocation "root"
;;                                        :invocationStrategy "once"
;;                                        :overrideCommand ["python3"
;;                                                          "x.py"
;;                                                          "check"
;;                                                          "--json-output"])
;;                  :linkedProjects ["Cargo.toml"
;;                                   "src/tools/x/Cargo.toml"
;;                                   "src/bootstrap/Cargo.toml"
;;                                   "src/tools/rust-analyzer/Cargo.toml"
;;                                   "compiler/rustc_codegen_cranelift/Cargo.toml"
;;                                   "compiler/rustc_codegen_gcc/Cargo.toml"]
;;                  :rustfmt ( :overrideCommand ["build/host/rustfmt/bin/rustfmt"
;;                                               "--edition=2021"])
;;                  :procMacro ( :server "build/host/stage0/libexec/rust-analyzer-proc-macro-srv"
;;                                       :enable t)
;;                  :cargo ( :buildScripts ( :enable t
;;                                                   :invocationLocation "root"
;;                                                   :invocationStrategy "once"
;;                                                   :overrideCommand ["python3"
;;                                                                     "x.py"
;;                                                                     "check"
;;                                                                     "--json-output"])
;;                                         :sysrootSrc "./library"
;;                                         :extraEnv (:RUSTC_BOOTSTRAP "1"))
;;                  :rustc ( :source "./Cargo.toml" )))))))


(define-minor-mode prose-mode
  "Set up a buffer for prose editing.
    This enables or modifies a number of settings so that the
    experience of editing prose is a little more like that of a
    typical word processor."
  :init-value nil :lighter " Prose" :keymap nil
  (if prose-mode
      (progn
        (when (fboundp 'writeroom-mode)
          (writeroom-mode 1))
        (setq truncate-lines nil)
        (setq word-wrap t)
        (setq cursor-type 'bar)
        (when (eq major-mode 'org)
          (kill-local-variable 'buffer-face-mode-face))
        (buffer-face-mode 1)
        (setq-local blink-cursor-interval 0.6)
        (setq-local show-trailing-whitespace nil)
        (setq-local line-spacing 0.2)
        (setq-local electric-pair-mode nil)
        (ignore-errors (flyspell-mode 1))
        (visual-line-mode 1))
    (kill-local-variable 'truncate-lines)
    (kill-local-variable 'word-wrap)
    (kill-local-variable 'cursor-type)
    (kill-local-variable 'blink-cursor-interval)
    (kill-local-variable 'show-trailing-whitespace)
    (kill-local-variable 'line-spacing)
    (kill-local-variable 'electric-pair-mode)
    (buffer-face-mode -1)
    (flyspell-mode -1)
    (visual-line-mode -1)
    (when (fboundp 'writeroom-mode)
      (writeroom-mode 0))))



(setq haskell-compiler-type 'ghc
      haskell-process-type 'ghci)


(defun tmux-attach-env-update ()
  "Update ssh env when attaching to previous tmux."
  (interactive)
  (let ((sshPath (substring (shell-command-to-string "ls -t /tmp/ssh-*/agent.* | head -n 1") 0 -1)))
    (setenv "SSH_AUTH_SOCK" sshPath))
  (let ((krbPath (substring (shell-command-to-string (format "ls -t $(find /tmp/krb5* -uid %s) | head -n 1" (user-uid))) 0 -1)))
    (setenv "KRB5CCNAME" krbPath)))

;;; publish alist
;; Define the publishing project
;; (setq org-publish-project-alist
;;       (list
;;        (list "my-org-site"
;;              :recursive t
;;              :base-directory "./content"
;;              :publishing-directory "./public"
;;              :publishing-function 'org-html-publish-to-html)))

;; ;; Generate the site output
;; (org-publish-all t)

(use-package async
  ;;:demand t
  :init
  (dired-async-mode 1)
  :config
  (async-bytecomp-package-mode 1)
  (add-to-list 'display-buffer-alist '("*Async Shell Command*" display-buffer-no-window (nil))))


;;; org protocol projects alist

(setq org-protocol-project-alist
      '(("Worg"
         :base-url "https://orgmode.org/worg/"
         :working-directory "/home/user/worg/"
         :online-suffix ".html"
         :working-suffix ".org")
        ("My local Org-notes"
         :base-url "http://localhost/org/"
         :working-directory "/home/user/org/"
         :online-suffix ".html"
         :working-suffix ".org")))
;;; Projects alist


(global-set-key (kbd "C-x p p") 'project-switch-magit)

(global-set-key (kbd "C-x k") 'kill-current-buffer)

(global-set-key (kbd "M-p") 'backward-paragraph)
(global-set-key (kbd "M-n") 'forward-paragraph)

(global-unset-key (kbd "C-t"))

(global-set-key (kbd "M-o") 'ace-window)

(global-set-key (kbd "C-,") 'yank)
(global-set-key (kbd "M-u") 'undo)
(global-set-key (kbd "M-r") 'undo-redo)

(global-set-key (kbd "<f1>") (lambda () (interactive) (project-shell-history)))
(global-set-key (kbd "<f2>") (lambda () (interactive) (project-shell-history "<2>")))

(global-set-key (kbd "<f5>") 'project-compile)
(global-set-key (kbd "<f3>") 'next-error)
(global-set-key (kbd "S-<f5>") 'project-recompile)

;; load epkgs
;;(require 'alarm)
;; load modules
;;(require 'get-commit-data)
(require 'web-services)
(require 'my-tmux)
(require 'my-env)
(require 'my-ledger)
(require 'git-clone)
(require 'project-shell)
(require 'org-report)
(require 'org-next-event)
(require 'org-external)
(require 'org-external-test)
(require 'elcast )
(require 'foiltex-mode)
(require 'my-elfeed)
(require 'my-hs-ps)
(require 'my-tailmacs)
(require 'ya-org-capture)
(require 'bannedit)
(require 'emacs-test)
;; error cache must be active
;;(require ' ry-org-scrum)
;;(require 'eglot-ltex)
;;uncomment on debug
;;(require 'my-dired)
(require 'macro-expander)
;; enable it only in rust projects
;;(require 'rustowlsp)
;; choose this over native ob-haskell?
;;(require 'org-haskell)
;;(require 'my-phone)
;; fix void vars like url
;; fix regex
;;(require 'typo-regex)
;;(require 'w3m-mpv)
                                        ;(require 'w3m-tor)
;;; init.el ends here
