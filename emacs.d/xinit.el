;;; init.el --- This file contains my Emacs configuration
;;; -*- lexical-binding: t -*-

;; Copyright (C) 2025   Tristan de Cacqueray
;; by 0xameer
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
;; Author: Sameer Gupta
;; Keywords: emacs config
;; URL: https://sr.ht:~carnotweat/hermitenv
;; License: GNU General Public License >= 3
;; Package-Requires: ((emacs "30"))
;; TODO commmentary if any
;; For the best experience, I recommend building your own Emacs from scratch,
;; one option at a time, checkout these resources:
;; - https://systemcrafters.net/emacs-essentials/absolute-beginners-guide-to-emacs/
;; - https://github.com/purcell/emacs.d

;; globals, OS  and display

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


(when (display-graphic-p)
  (defun read-unicode-char (c1 c2 c3 c4 _trailing_space_ignored)
    "Convert unicode input C1 C2 C3 C4 to the corresponding insert char call."
    (interactive "c\nc\nc\nc\nc")
    (insert-char (string-to-number (format "%c%c%c%c" c1 c2 c3 c4) 16)))
  (define-key global-map (kbd "C-S-u") 'read-unicode-char))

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
(setq make-backup-files nil)

(setq custom-file (locate-user-emacs-file "custom.el"))
(when (file-exists-p custom-file) (load custom-file))

(setq locale-coding-system 'utf-8)
(set-terminal-coding-system 'utf-8-unix)
(set-keyboard-coding-system 'utf-8)
(set-selection-coding-system 'utf-8)
(prefer-coding-system 'utf-8)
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
(add-to-list 'ispell-skip-region-alist '("^```" . "```$"))

(defun unpropertize-kill-ring ()
  "Remove text properties for kill ring entries."
  (setq kill-ring (mapcar 'substring-no-properties kill-ring)))
(add-hook 'kill-emacs-hook 'unpropertize-kill-ring)


;;; earlt init and use-package

(unless (daemonp)
  (setq server-name (concat server-name (number-to-string (emacs-pid))))
  (server-start))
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

(require 'list-packages)
;;; Unmodded and critical to load any thing right
(unless (getenv "NIX_PATH")
  ;;(unless package-archive-contents (package-refresh-contents))
  ;;(require 'use-package-ensure)
  ;;(setq use-package-always-ensure t)
  )
(load-library "custom-runtime-env")
(load-library "ob")
(load-library "ob-haskell")
(require 'ob-python)
(setq org-babel-python-command "python3")

;; NIX related
(dolist (path load-path)
  (when (string-match-p "/nix/store/[a-z0-9]\\{32\\}-emacs-packages-deps.*" path)
    (dolist (autoload-file (directory-files path t "-autoloads.el"))
      (with-demoted-errors "init.el error: %s"
        (load autoload-file nil t)))))
;; modules dir
(add-to-list 'load-path (concat user-emacs-directory "lisp/"))
(add-to-list 'load-path (concat user-emacs-directory "yasnippets/"))
(require 'my-macros)

(autoload 'bash-completion-dynamic-complete
  "bash-completion"
  "BASH completion hook")
(add-hook 'shell-dynamic-complete-functions
          'bash-completion-dynamic-complete)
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

;;(add-to-list 'load-path (concat ocamlformat-location "/share/emacs/site-lisp"))
;;; end of critical and unmodded
(setq package-enable-at-startup nil)
(gcmh-mode 1)
(setq package-native-compile t)
(setq warning-minimum-level :emergency)
(setq use-package-verbose t)

(fset #'jsonrpc--log-event #'ignore)

(when (native-comp-available-p)
  (setq native-comp-async-report-warnings-errors 'silent) ; Emacs 28 with native compilation
  (setq native-compile-prune-cache t)) ; Emacs 29

(setq warning-suppress-log-types '((comp) (bytecomp)))
(setq native-comp-async-report-warnings-errors 'silent)

(my/setq-multiple
 setq-default
 (inhibit-startup-buffer-menu . t)
 (inhibit-startup-screen . t)
 (inhibit-startup-echo-area-message . t)
 (initial-buffer-choice . nil)
 (initial-scratch-message . nil)
 (load-prefer-newer . t)
 (require-final-newline . t)
 (create-lockfiles . nil)
 (vc-follow-symlinks . t)
 (select-enable-primary . t)
 (select-enable-clipboard . nil)
 (tab-width . 4)
 (tab-always-indent . 'complete)
 (indent-tabs-mode . nil)
 (recentf-max-saved-items . 1024)
 (indicate-buffer-boundaries . 'left)
 (scroll-step . 1)
 (scroll-conservatively . 100)
 (visible-bell . nil)
 (mouse-yank-at-point . t)
 (kill-do-not-save-duplicates . t)
 (comint-input-ignoredups . t)
 (fill-column . 120)
 (sentence-end-double-space . nil)
 (frame-title-format . (list '(buffer-file-name "%f" (dired-directory dired-directory "%b"))))
 (read-process-output-max . (* 4 1024 1024))
 (process-adaptive-read-buffering . nil)
 (auth-sources . '("~/.authinfo.gpg" "~/.local/share/password-store/"))
 (ispell-program-name . "aspell")
 (dired-auto-revert-buffer . t)
 (dired-dwim-target . t)
 (bookmark-save-flag . 1)
 (ediff-window-setup-function . 'ediff-setup-windows-plain)
 (enable-recursive-minibuffers . t)
 (apropos-do-all . t))


;;(use-package diminish)
;; org mode directories
(setq my/org-agenda-directory "~/org/gtd/")
;;(setq wg-session-file "~/.emacs.d/.emacs_workgroups")
(require 'cl-lib)
(require 'find-lisp)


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

;;; use sensitive packages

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

       (setenv "SSH_AUTH_SOCK" (expand-file-name "ssh-agent" (getenv "XDG_RUNTIME_DIR")))
       (if (display-graphic-p) "x"   "nox"))
      (t (error "Unsupported window-system") nil)
      ;;(exec-path-from-shell-initialize)
      )

;; use non sensitive pkgs with basic pattern
(require 'haskell-snippets)
(require 'jedi)
(require 'dash)
(require 'xclip)
(require 'cedit)
(require 'paredit)
(require 'font-utils)
(require 'ucs-utils)
(require 'list-utils)
(require 'unicode-fonts)
(unicode-fonts-setup)
(require 'whitespace-cleanup-mode)
(require 'eglot)
(setq jedi:complete-on-dot t)                 ; optional
(require 'epc)
(require 'deferred)
(require 'company-jedi)
(require 'python-environment)

;; custom defuns and defcustom. stray hooks and evals, setq, add to ;ist express later
(add-to-list 'auto-mode-alist '("\\.lagda.md\\'" . agda2-mode))
(add-to-list 'auto-mode-alist '("\\.agda\\'" . agda2-mode))
(add-to-list 'auto-mode-alist '("\\.lhs\\'" . haskell-literate-mode))
(setq compilation-environment '("TERM=xterm-256color"))
(setq haskell-compiler-type 'ghc
      haskell-process-type 'ghci)

(add-to-list 'org-src-lang-modes '("html" . html)
             )
(font-lock-add-keywords 'org-mode
                        '(("\\(src_\\)\\([^[{]+\\)\\(\\[:.*\\]\\){\\([^}]*\\)}"
                           (1 '(:foreground "black" :weight 'normal :height 10)) ; src_ part
                           (2 '(:foreground "cyan" :weight 'bold :height 75 :underline "red")) ; "lang" part.
                           (3 '(:foreground "#555555" :height 70)) ; [:header arguments] part.
                           (4 'org-code) ; "code..." part.
                           )))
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
(defun tmux-attach-env-update ()
  "Update ssh env when attaching to previous tmux."
  (interactive)
  (let ((sshPath (substring (shell-command-to-string "ls -t /tmp/ssh-*/agent.* | head -n 1") 0 -1)))
    (setenv "SSH_AUTH_SOCK" sshPath))
  (let ((krbPath (substring (shell-command-to-string (format "ls -t $(find /tmp/krb5* -uid %s) | head -n 1" (user-uid))) 0 -1)))
    (setenv "KRB5CCNAME" krbPath)))
;; (defun my/k8s-apply ()
;;   "Apply current yaml file to the current kubernetes context."
;;   (interactive)
;;   (let ((default-directory (file-name-directory buffer-file-name)))
;;     (compile (format "kubectl apply -f %s" buffer-file-name))))

;; (defun my/k8s-delete ()
;;   "Delete current yaml file to the current kubernetes context."
;;   (interactive)
;;   (let ((default-directory (file-name-directory buffer-file-name)))
;;     (compile (format "kubectl delete -f %s" buffer-file-name))))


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

(setq completion-at-point-functions
      (list
       (cape-company-to-capf
        (apply-partially #'company--multi-backend-adapter
                         '(company-dabbrev company-elisp)))))
(setq hippie-expand-try-functions-list
      '(
        try-expand-dabbrev
        try-expand-dabbrev-all-buffers
        try-complete-lisp-symbol-partially
        try-complete-lisp-symbol
        try-complete-file-name-partially
        try-complete-file-name
        ))
(eval-after-load 'magit
  '(define-key magit-mode-map "h"
               #'my/visit-pull-request-url-gitlab))
(defcustom xameer-forge-root
  "https://gitlab.com/xameer"
  "Root of usual forge")
(when (fboundp 'magit-gh-pulls-mode)
  (eval-after-load 'magit
    '(define-key magit-mode-map "#gg"
                 #'my/load-gh-pulls-mode))
  (add-hook 'magit-mode-hook #'my/add-PR-fetch)

  (defun my/load-gh-pulls-mode ()
    "Start `magit-gh-pulls-mode' only after a manual request."
    (interactive)
    (require 'magit-gh-pulls)
    (add-hook 'magit-mode-hook #'turn-on-magit-gh-pulls)
    (magit-gh-pulls-mode 1)
    (magit-gh-pulls-reload)))
;; imperative custom bining and adding hooks
;; t's a side-effectful imperative action, not a static declaration.
(defun my/add-PR-fetch ()
  "If refs/pull is not defined on a GH repo, define it."
  (let ((fetch-address "+refs/pull/*/head:refs/pull/origin/*")
        (magit-remotes (magit-get-all "remote" "origin" "fetch")))
    (unless (or (not magit-remotes)
                (member fetch-address magit-remotes))
      (when (string-match "github" (magit-get "remote" "origin" "url"))
        (magit-git-string
         "config" "--add" "remote.origin.fetch"
         fetch-address)))))

(add-hook 'magit-mode-hook #'my/add-PR-fetch)

(defun my/navigate-to-projects ()
  "Open a `dired' buffer in my personal project directory."
  (interactive)
  (dired "~/projects"))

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


(defun my/add-nix-envrc-file ()
  "If it doesn't already exist create a .envrc file containing 'use
    nix' in the current directory."
  (interactive)
  (let ((envrc (expand-file-name ".envrc")))
    (if (file-exists-p envrc)
        (message "Envrc file already exists")
      (write-region "use nix" nil envrc))))

;; (defun my/project-vterm ()
;;   "Open a `vterm' session in the project root of the current
;;     project.  Prompt if no project can be found."
;;   (interactive)
;;   (let ((default-directory (project-root (project-current t))))
;;     (vterm)))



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


(defun erc-libera ()
  (interactive)
  (erc-tls :server    "irc.libera.chat"
           :port      6697
           :nick      "NICK"
           :full-name "FULL_NAME"))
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
(defun my/dired-mode-hook ()
  (setq-local truncate-lines t))

(defun my/find-org-files (directory)
  (find-lisp-find-files directory "\.org$"))

;; Text sacale
;; Define a list of modes to enable or disable during presentation
(defvar my/presentation-mode-toggle-list
  '((helm-mode . -1)
    ;; Uncomment below lines if you want these modes toggled too
    ;; (global-display-line-numbers-mode . -1)
    ;; (ido-ubiquitous-mode . 1)
    )
  "Alist of modes to toggle during presentation with corresponding argument.")

;; Generic function to toggle modes based on the list
(defun my/presentation-toggle-modes (arg)
  "Toggle modes in `my/presentation-mode-toggle-list` with ARG.
If ARG is -1, disable those modes; if 1 enable them."
  (dolist (mode-pair my/presentation-mode-toggle-list)
    (let ((mode (car mode-pair))
          (default-arg (cdr mode-pair)))
      (funcall mode (or arg default-arg)))))

;; Presentation on function uses toggle with arg -1 (disable)
(defun my-presentation-on ()
  (my/presentation-toggle-modes -1)
  ;; Add any additional setup here
  )

;; Presentation off function uses toggle with arg 1 (enable)
(defun my-presentation-off ()
  (my/presentation-toggle-modes 1)
  ;; Add any additional teardown here
  )

;; Add hooks as before
(add-hook 'presentation-on-hook #'my-presentation-on)
(add-hook 'presentation-off-hook #'my-presentation-off)


;; last attempt for the day worked using progn instead of hooks
(org-babel-do-load-languages
 'org-babel-load-languages
 '((emacs-lisp . t)
   (shell . t)
   (nix . t)
   (python . t)
   (jupyter . t)
   (haskell . t)
   ))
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
(my/do-block
 (setq uniquify-ignore-buffers-re "^\\*") ; don't muck with special buffers
 (setq uniquify-buffer-name-style 'forward)
 (setq uniquify-separator "/"))

(my/do-block
 (setq mode-line-right-align-edge 'right-margin)
 (setq-default mode-line-format
               '("%e" mode-line-front-space
                 (:propertize ("" mode-line-mule-info mode-line-client mode-line-modified mode-line-remote)
                              display (min-width (5.0)))
                 mode-line-frame-identification
                 mode-line-buffer-identification
                 "   "
                 mode-line-position
                 (vc-mode vc-mode)
                 "  "
                 mode-line-modes
                 mode-line-misc-info))
 (setq-default display-time-format "%Y-%m-%d %a %H:%M")
 (display-time-mode))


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



;; Load macros

;; builtin macros  cond, when, if, progn, and dolist
;; contib macro use-package

;; Use my/add-hook for standalone hooks beyond use-package hooks
(my/add-hook 'haskell-mode-hook 'company-mode)
(my/add-hook 'python-mode-hook 'company-mode)
(my/add-hook 'haskell-mode-hook #'hindent-mode)
(my/add-hook 'rust-mode-hook 'company-mode)
(my/add-hook 'haskell-mode-hook #'flycheck-haskell-setup)
(my/add-hook 'interactive-haskell-mode-hook 'ac-haskell-process-setup)
(my/add-hook 'haskell-interactive-mode-hook 'ac-haskell-process-setup)
(my/add-hook 'markdown-mode-hook 'eglot-ensure)
(my/add-hook 'prog-mode-hook 'rainbow-delimiters-mode)
(my/add-hook 'python-mode-hook 'jedi:setup)
(my/add-hook 'prog-mode-hook 'direnv--maybe-update-environment)

;; Grouped variable settings using my/setq-multiple

(my/setq-multiple setq-default
                  (inhibit-startup-buffer-menu . t)
                  (inhibit-startup-screen . t)
                  (inhibit-startup-echo-area-message . t)
                  (initial-buffer-choice . nil)
                  (initial-scratch-message . nil)
                  (load-prefer-newer . t)
                  (require-final-newline . t)
                  (create-lockfiles . nil)
                  (vc-follow-symlinks . t)
                  (select-enable-primary . t)
                  (select-enable-clipboard . nil)
                  (tab-width . 4)
                  (tab-always-indent . 'complete)
                  (indent-tabs-mode . nil)
                  (recentf-max-saved-items . 1024)
                  (indicate-buffer-boundaries . 'left)
                  (scroll-step . 1)
                  (scroll-conservatively . 100)
                  (visible-bell . nil)
                  (mouse-yank-at-point . t)
                  (kill-do-not-save-duplicates . t)
                  (comint-input-ignoredups . t)
                  (fill-column . 120)
                  (sentence-end-double-space . nil)
                  (frame-title-format . (list '(buffer-file-name "%f" (dired-directory dired-directory "%b"))))
                  (read-process-output-max . (* 4 1024 1024))
                  (process-adaptive-read-buffering . nil)
                  (auth-sources . '("~/.authinfo.gpg" "~/.local/share/password-store/"))
                  (ispell-program-name . "aspell")
                  (dired-auto-revert-buffer . t)
                  (dired-dwim-target . t)
                  (bookmark-save-flag . 1)
                  (ediff-window-setup-function . 'ediff-setup-windows-plain)
                  (enable-recursive-minibuffers . t)
                  (apropos-do-all . t))

;; Grouped global keybindings using my/global-set-keys
(my/global-set-keys
 ("C-x p p" . project-switch-magit)
 ("C-x k" . kill-current-buffer)
 ("M-p" . backward-paragraph)
 ("M-n" . forward-paragraph)
 ("M-o" . ace-window)
 ("C-," . yank)
 ("M-u" . undo)
 ("M-r" . undo-redo)
 ("<f1>" . (lambda () (interactive) (project-shell-history)))
 ("<f2>" . (lambda () (interactive) (project-shell-history "<2>")))
 ("<f5>" . project-compile)
 ("<f3>" . next-error)
 ("S-<f5>" . project-recompile))
;; multiple interactive commands named with my/ prefix that perform similar interaction
;; check project root,t  then run shell cmd
;; encapsulating the common rt behavior with higher order funcs
;; some  commands, need to remain explicit because of their unique, often stateful logic.
;; helper, returning closures capturing command strings and buffers.
;;njecting shared pre-flight checks (like verifying current project existence) ensures uniform runtime safety without code repetition
;;w3m
(my/use-package-w3m-utils w3m-utils
                          :config
                          (defun w3m-skip-in-google ()
                            "For a Google Search, skip to the first result."
                            (beginning-of-buffer)
                            (search-forward-regexp "[0-9, ]+ results")
                            (forward-line 2)
                            (recenter-top-bottom 0))

                          (defun w3m-skip-in-stackoverflow ()
                            "Skip to relevant part in StackOverflow results."
                            (beginning-of-buffer)
                            (search-forward-regexp "^   ")
                            (forward-line -2)
                            (recenter-top-bottom 0))

                          (defun w3m-hide-stuff (url)
                            "Call screen cleaning functions based on URL."
                            (interactive)
                            (cond ((string-match "google\\.com/search" url) (w3m-skip-in-google))
                                  ((string-match "stackoverflow.com" url) (w3m-skip-in-stackoverflow)))))
;;; ghc utils

(my/use-package-haskell-ghc-utils haskell-ghc-utils
                                  :config

                                  (defvar ghc-repo-url "https://gitlab.haskell.org/ghc/ghc/")

                                  (defun rgrep-ghc (regexp)
                                    (interactive (list (progn (grep-compute-defaults) (grep-read-regexp))))
                                    (rgrep regexp "*hs" (concat ghc-location "/compiler/")))

                                  (defun compile-ghc ()
                                    (interactive)
                                    (save-some-buffers (not compilation-ask-about-save)
                                                       (if (boundp 'compilation-save-buffers-predicate)
                                                           compilation-save-buffers-predicate))
                                    (let ((compile-command
                                           (concat "EXTRA_HC_OPTS=-ferror-spans "
                                                   (if (boundp 'ghc-compile)
                                                       (concat "cd " ghc-location "; " ghc-compile)
                                                     (concat "cd " ghc-location "/ghc; make 2")))))
                                      (compilation-start compile-command 'haskell-compilation-mode))
                                    (set-buffer "*haskell-compilation*")
                                    (setq default-directory ghc-location))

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
                                    "Open a GHC style note."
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
                                        (message (format "No note found with title: %s" note-str))))

                                    (global-set-key (kbd "M-c") 'rgrep-ghc)

                                    (org-link-set-parameters
                                     "mr"
                                     :follow (lambda (url arg)
                                               (browse-url (concat ghc-repo-url "-/merge_requests/" url) arg)))
                                    (org-link-set-parameters
                                     "t"
                                     :follow (lambda (url arg)
                                               (browse-url (concat ghc-repo-url "-/issues/" url) arg)))
                                    ))



;; gitlab magit forge

(my/use-package-magit-forge-command magit
                                    :commands (my/visit-pull-request-url-gitlab my/visit-pull-request-url)
                                    :config
                                    (progn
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

                                      (eval-after-load 'magit
                                        '(progn
                                           (define-key magit-mode-map "h" #'my/visit-pull-request-url-gitlab)
                                           (when (fboundp 'magit-gh-pulls-mode)
                                             (define-key magit-mode-map "#gg" #'my/load-gh-pulls-mode))))

                                      (defun my/load-gh-pulls-mode ()
                                        "Start `magit-gh-pulls-mode' on demand."
                                        (interactive)
                                        (require 'magit-gh-pulls)
                                        (add-hook 'magit-mode-hook #'turn-on-magit-gh-pulls)
                                        (magit-gh-pulls-mode 1)
                                        (magit-gh-pulls-reload))

                                      (defun my/add-PR-fetch ()
                                        "If refs/pull is not defined on a GH repo, define it."
                                        (let ((fetch-address "+refs/pull/*/head:refs/pull/origin/*")
                                              (magit-remotes (magit-get-all "remote" "origin" "fetch")))
                                          (unless (or (not magit-remotes)
                                                      (member fetch-address magit-remotes))
                                            (when (string-match "github" (magit-get "remote" "origin" "url"))
                                              (magit-git-string
                                               "config" "--add" "remote.origin.fetch"
                                               fetch-address)))))

                                      (add-hook 'magit-mode-hook #'my/add-PR-fetch)))

;;; more custom defuns
(require 'hindent)
(require 'haskell-interactive-mode)
(require 'flycheck-haskell)
;; (let ((my-ghcup-path (expand-file-name "~/.ghcup/bin")))
;;   (setenv "PATH" (concat my-ghcup-path ":" (getenv "PATH")))
;;   (add-to-list 'exec-path my-ghcup-path))
(add-hook 'haskell-mode-hook #'hindent-mode)
(add-hook 'haskell-mode-hook #'flycheck-haskell-setup)
(define-key haskell-mode-map (kbd "C-c C-t") 'haskell-mode-show-type-at)
(define-key haskell-mode-map (kbd "C-c C-l") 'haskell-process-load-file)

(require 'ac-haskell-process) ; if not installed via package.el
(add-hook 'interactive-haskell-mode-hook 'ac-haskell-process-setup)
(add-hook 'haskell-interactive-mode-hook 'ac-haskell-process-setup)
(add-hook 'haskell-interactive-mode-hook 'company-mode)
(eval-after-load "auto-complete"
  '(add-to-list 'ac-modes 'haskell-interactive-mode))
(require 'company-ghci)
(require 'company-quickhelp)
(require 'hs-lint)    ;; https://gist.github.com/1241059
(require 'haskell-ac) ;; https://gist.github.com/1241063
(require 'ox-pandoc)
(add-hook 'markdown-mode-hook 'pandoc-mode)

(push 'company-ghci company-backends)

(setq
 haskell-process-suggest-remove-import-lines t
 haskell-process-auto-import-loaded-modules t
 haskell-process-log t)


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

(defun my/python-mode-hook ()
  (add-to-list 'company-backends 'company-jedi))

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

(defun my/run-command-in-project (cmd buffer-name)
  "Run CMD in project root, display output in BUFFER-NAME."
  (let ((default-directory (or (project-root (project-current)) default-directory)))
    (compilation-start cmd nil (lambda (_) buffer-name))))

(defun my/make-project-command (cmd buffer-name)
  "Return interactive command running CMD in project buffer BUFFER-NAME."
  (lambda ()
    (interactive)
    (my/run-command-in-project cmd buffer-name)))

;; Define commands with common implementation
(defalias 'my/project-compile (my/make-project-command "make" "*Project Compile*"))
(defalias 'my/project-recompile (my/make-project-command "make clean && make" "*Project Recompile*"))
(defalias 'my/project-shell-clear (my/make-project-command "clear" "*Project Shell Clear*"))

;; checks
(defun my/pre-command-check (&rest _args)
  (unless (project-current)
    (error "Not inside any project")))

(advice-add 'my/project-compile :before #'my/pre-command-check)
(advice-add 'my/project-recompile :before #'my/pre-command-check)
(advice-add 'my/project-shell-clear :before #'my/pre-command-check)

;; --- Advice for common pre-checks around project commands ---
(defun my/project-pre-check (&rest _args)
  (unless (project-current)
    (user-error "No active project")))

(advice-add 'my/project-compile :before #'my/project-pre-check)
(advice-add 'my/project-recompile :before #'my/project-pre-check)
(advice-add 'my/project-shell-clear :before #'my/project-pre-check)
(advice-add 'my/project-switch-magit :before #'my/project-pre-check)

;; --- Property list for project commands and buffers ---
(defvar my/project-commands
  '((compile :cmd "make" :buffer "*Project Compile*")
    (recompile :cmd "make clean && make" :buffer "*Project Recompile*")
    (shell-clear :cmd "clear" :buffer "*Project Shell Clear*")
    (shell-history :cmd "history" :buffer "*Project Shell History*")
    (shell-history-2 :cmd "history 2" :buffer "*Project Shell History 2*")))

(defun my/run-project-command (name)
  "Run a project command by NAME, using property list."
  (interactive
   (list (intern (completing-read "Command: " (mapcar #'car my/project-commands)))))
  (let* ((entry (assoc name my/project-commands))
         (cmd (plist-get (cdr entry) :cmd))
         (buffer (plist-get (cdr entry) :buffer)))
    (unless entry
      (user-error "Unknown command %s" name))
    (my/run-command-in-project cmd buffer)))

;; --- cl-defun with keyword arguments for command factories ---
(cl-defun my/make-project-command (&key command buffer-name pre-check-fn)
  "Create interactive command running COMMAND in BUFFER-NAME."
  (lambda ()
    (interactive)
    (when (or (not pre-check-fn) (funcall pre-check-fn))
      (my/run-command-in-project command buffer-name))))

;; Using this to define commands cleanly
(defalias 'my/project-compile
  (my/make-project-command :command "make" :buffer-name "*Project Compile*"
                           :pre-check-fn #'project-current))
(defalias 'my/project-recompile
  (my/make-project-command :command "make clean && make"
                           :buffer-name "*Project Recompile*"
                           :pre-check-fn #'project-current))
(defalias 'my/project-shell-clear
  (my/make-project-command :command "clear"
                           :buffer-name "*Project Shell Clear*"
                           :pre-check-fn #'project-current))

;; --- pcase for dispatching command types ---
(defun my/project-command-dispatch (command-type)
  "Dispatch project command based on COMMAND-TYPE keyword."
  (pcase command-type
    ('compile (my/run-project-command 'compile))
    ('recompile (my/run-project-command 'recompile))
    ('shell-clear (my/run-project-command 'shell-clear))
    ('shell-history (my/run-project-command 'shell-history))
    ('shell-history-2 (my/run-project-command 'shell-history-2))
    (_ (user-error "Unknown project command"))))

;; define minor mode macro
(my/define-minor-mode
 prose-mode
 "Set up a buffer for prose editing.
This enables or modifies a number of settings so that the
experience of editing prose is a little more like that of a
typical word processor."
 " Prose"
 nil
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

;; domain specific :
(my/use-package-project-command magit
                                :config
                                (my/project-pre-check))

(my/use-package-project-command vterm
                                :commands (my/project-vterm my/project-edit-dir-local-variable)
                                :config
                                (defun my/project-vterm ()
                                  "Open a `vterm' session in the project root of the current project. Prompt if no project can be found."
                                  (interactive)
                                  (let ((default-directory (project-root (project-current t))))
                                    (vterm)))

                                (defun my/project-edit-dir-local-variable (mode variable value)
                                  "Edit directory-local variables in the root directory of the current project."
                                  (interactive
                                   (let (variable)
                                     (require 'files-x)
                                     (list
                                      (read-file-local-variable-mode)
                                      (setq variable (read-file-local-variable "Add or edit directory-local variable"))
                                      (read-file-local-variable-value variable))))
                                  (let ((default-directory (project-root (project-current t))))
                                    (modify-dir-local-variable mode variable value 'add-or-replace))))


;; --- Property list for global keybindings ---
(defvar my/global-keybindings
  '(("C-x p p" . project-switch-magit)
    ("C-x k" . kill-current-buffer)
    ("M-p" . backward-paragraph)
    ("M-n" . forward-paragraph)
    ("M-o" . ace-window)
    ("C-," . yank)
    ("M-u" . undo)
    ("M-r" . undo-redo)))

;; Apply global keybindings
(dolist (keybind my/global-keybindings)
  (global-set-key (kbd (car keybind)) (cdr keybind)))

;; --- Hook setup consolidated using property lists and domain macros ---
(defvar my/prog-mode-hooks
  '(rainbow-delimiters-mode
    whitespace-mode
    apheleia-mode))

(dolist (hook-fn my/prog-mode-hooks)
  (add-hook 'prog-mode-hook hook-fn))

;; --- Example cl-defun for mode enablement with keyword args ---
(cl-defun my/enable-minor-mode (&key mode-hook mode-fn)
  "Add MODE-FN to MODE-HOOK."
  (add-hook mode-hook mode-fn))

(my/enable-minor-mode :mode-hook 'prog-mode-hook :mode-fn #'rainbow-delimiters-mode)
(my/enable-minor-mode :mode-hook 'prog-mode-hook :mode-fn #'whitespace-mode)

;; --- Closures for lazy evaluation in command definitions ---
(defvar my/lazy-commands
  (list (cons 'compile (my/make-project-command :command "make" :buffer-name "*Compile*"))
        (cons 'recompile (my/make-project-command :command "make clean && make" :buffer-name "*Recompile*"))))

;; Provide interactive accessors
(defun my/execute-lazy-command (cmd-name)
  (interactive
   (list (intern (completing-read "Lazy cmd: " (mapcar #'car my/lazy-commands)))))
  (let ((cmd (cdr (assoc cmd-name my/lazy-commands))))
    (if cmd (funcall cmd)
      (user-error "Unknown command"))))

;; --- Consolidate mode hooks in a property list ---
(defvar my/mode-hooks
  '((prog-mode
     . (rainbow-delimiters-mode
        whitespace-mode
        apheleia-mode))
    (text-mode
     . (auto-fill-mode
        visual-line-mode))
    (python-mode
     . (eglot-ensure
        flycheck-mode))
    (emacs-lisp-mode
     . (eldoc-mode
        flycheck-mode))))

;; Add hooks via iteration
(dolist (mode-entry my/mode-hooks)
  (let ((mode-hook (intern (concat (symbol-name (car mode-entry)) "-hook")))
        (hooks (cdr mode-entry)))
    (dolist (fn hooks)
      (add-hook mode-hook fn))))

;; --- Consolidate global keybindings in an alist ---
(defvar my/global-keybindings
  '(("C-x p p" . project-switch-magit)
    ("C-x k"   . kill-current-buffer)
    ("M-p"     . backward-paragraph)
    ("M-n"     . forward-paragraph)
    ("M-o"     . ace-window)
    ("C-,"     . yank)
    ("M-u"     . undo)
    ("M-r"     . undo-redo)))

;; Apply global keybindings safely
(dolist (binding my/global-keybindings)
  (global-set-key (kbd (car binding)) (cdr binding)))

;; --- Hook Setup for Formatter and Eglot modes ---
(defvar my/formatter-hook 'prog-mode-hook)
(add-hook my/formatter-hook 'apheleia-mode)

(defvar my/eglot-modes
  '(python-mode c-mode c++-mode emacs-lisp-mode))
(dolist (mode my/eglot-modes)
  (add-hook (intern (concat (symbol-name mode) "-hook"))
            'eglot-ensure))
(use-package dart-mode)
(use-package wgrep)
(use-package magit
  :config
  (transient-append-suffix 'magit-push "-F"
    '(1 "-m" "Create Merge Request" "--push-option=merge_request.create"))
  (global-set-key (kbd "C-x g") 'magit-status)
  (magit-auto-revert-mode))
(use-package server
  :defer 2
  :ensure f
  :commands (server-start server-running-p)
  :init (unless (server-running-p)
          (server-start)))
(unless (daemonp)
  (setq server-name (concat server-name (number-to-string (emacs-pid))))
  (server-start))



;; The rest of your snippets involving  `company-org-block`, etc., would follow a similar pattern, with appropriate keywords, hooks, and setups, using the macro for a unified, declarative style.


;; expansion
;; (use-package eglot-mode
;;   :hook ((python-mode . eglot-ensure)
;;          (c-mode . eglot-ensure)
;;          (c++-mode . eglot-ensure)
;;          (emacs-lisp-mode . eglot-ensure)))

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
(require 'macro-expander)
(require 'org-web-tools)

;;; init.el ends here
