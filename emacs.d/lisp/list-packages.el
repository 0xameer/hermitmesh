;;; my-macros.el --- Macros for repetitive init.el patterns  -*- lexical-binding: t -*-


;; calling macros
;; Use my/use-package-basic for simple packages

(my/use-package-basic which-key
                      :config
                      (which-key-mode))

(my/use-package-basic circleci-api)

(my/use-package-basic password-store)

(my/use-package-basic ace-link
                      :config
                      (ace-link-setup-default))

(my/use-package-basic f
                      :demand t)

(my/use-package-basic s
                      :demand t)

(my/use-package-basic pylint)

(my/use-package-basic flycheck)

(my/use-package-basic ob-python
                      :after org)

(my/use-package-basic lsp-jedi)

(my/use-package-basic all-the-icons)

(my/use-package-basic diff-hl
                      :defer t
                      :after magit
                      :hook (prog-mode . diff-hl-mode)
                      (org-mode . diff-hl-mode)
                      (dired-mode . diff-hl-dired-mode)
                      (magit-post-refresh . diff-hl-magit-post-refresh))

(my/use-package-basic multiple-cursors
                      :bind (("C->" . mc/mark-next-like-this)
                             ("C-<" . mc/mark-previous-like-this)))

(my/use-package-basic tempel-collection
                      :after tempel)

(my/use-package-basic edit-indirect
                      :defer t)

(my/use-package-basic remind-bindings
                      :hook (after-init . remind-bindings-initialise)
                      :bind (("C-c C-d" . remind-bindings-togglebuffer)
                             ("C-c M-d" . remind-bindings-specific-mode)))

(my/use-package-basic dired-collapse
                      :hook (dired-mode . dired-collapse-mode))

(my/use-package-basic yasnippet
                      :custom (yas-prompt-functions '(yas-ido-prompt))
                      :config
                      (use-package yasnippet-snippets)
                      (yas-global-mode 1)
                      (add-to-list 'yas-snippet-dirs (locate-user-emacs-file "snippets"))
                      (yas-reload-all))

(my/use-package-basic magit-todos
                      :after magit
                      :config (magit-todos-mode 1))

(my/use-package-basic embark-consult
                      :hook (embark-collect-mode . consult-preview-at-point-mode))

(my/use-package-hook whitespace
                     ((prog-mode . whitespace-mode))
                     :diminish (whitespace-mode)
                     :custom (whitespace-style '(face trailing tabs empty space-after-tab space-before-tab tab-mark)))

(my/use-package-basic subword
                      :diminish subword-mode)

(my/use-package-basic rainbow-delimiters
                      :hook (prog-mode . rainbow-delimiters-mode))

(my/use-package-basic format-all
                      :defer t)

(my/use-package-basic ormolu
                      :hook (haskell-mode . ormolu-format-on-save-mode)
                      :bind (:map haskell-mode-map
                                  ("C-c r" . ormolu-format-buffer)))

(my/use-package-basic apheleia
                      :defer 11
                      :hook (prog-mode . apheleia-mode)
                      :config (apheleia-global-mode +1))

(my/use-package-basic erc
                      :custom
                      (erc-autojoin-channels-alist '(("freenode.net" "#elvish" "#hammerspoon" "#org-mode")))
                      :config
                      (erc-services-mode 1)
                      (erc-update-modules))

(my/use-package-basic vterm
                      :commands (vterm)
                      :custom (vterm-shell "/run/current-system/sw/bin/zsh")
                      :hook (vterm-mode . goto-address-mode)
                      :bind ("C-c t" . vterm))

(my/use-package-basic vterm-toggle
                      :after vterm
                      :demand t
                      :bind (:map vterm-mode-map
                                  ("<escape>" . vterm-send-C-c)
                                  ("M-T" . vterm-toggle)
                                  ("M-R" . vterm-toggle-cd)
                                  ("M-n" . vterm-toggle-forward)
                                  ("M-p" . vterm-toggle-backward))
                      :config
                      (setq vterm-toggle-scope 'dedicated)
                      (setq vterm-toggle-project-root t))

(my/use-package-basic direnv
                      :after exec-path-from-shell
                      :if (executable-find "direnv")
                      :hook (after-init . direnv-mode)
                      :config (direnv-mode 1))

(my/use-package-basic envrc
                      :defer t
                      :init (envrc-global-mode))

(my/use-package-basic dired-async
                      :commands dired-async-mode
                      :config (dired-async-mode 1))

(my/use-package-basic simpleclip
                      :if (display-graphic-p)
                      :config (simpleclip-mode))

(my/use-package-basic corfu
                      :bind (:map corfu-map ("SPC" . corfu-insert-separator))
                      :init (global-corfu-mode))

(my/use-package-basic corfu-terminal
                      :after corfu
                      :if (not (display-graphic-p))
                      :init (corfu-terminal-mode +1))

(my/use-package-basic cape
                      :bind ("C-c p" . cape-prefix-map)
                      :init
                      (add-hook 'completion-at-point-functions #'cape-dabbrev)
                      (add-hook 'completion-at-point-functions #'cape-file)
                      (add-hook 'completion-at-point-functions #'cape-elisp-block))

(my/use-package-basic vertico
                      :custom (vertico-count 20)
                      :bind (:map vertico-map
                                  ("<prior>" . vertico-scroll-down)
                                  ("<next>" . vertico-scroll-up))
                      :init (vertico-mode))

(my/use-package-basic anzu
                      :diminish
                      :config (global-anzu-mode))



(my/use-package-basic which-key
                      :config
                      (which-key-mode))

(my/use-package-basic circleci-api)

(my/use-package-basic password-store)

(my/use-package-basic ace-link
                      :config
                      (ace-link-setup-default))

(my/use-package-basic f
                      :demand t)

(my/use-package-basic s
                      :demand t)

(my/use-package-basic pylint)

(my/use-package-basic flycheck)

(my/use-package-basic ob-python
                      :after org)

(my/use-package-basic lsp-jedi)

(my/use-package-basic all-the-icons)

(my/use-package-basic diff-hl
                      :defer t
                      :after magit
                      :hook (prog-mode . diff-hl-mode)
                      (org-mode . diff-hl-mode)
                      (dired-mode . diff-hl-dired-mode)
                      (magit-post-refresh . diff-hl-magit-post-refresh))

(my/use-package-basic multiple-cursors
                      :bind (("C->" . mc/mark-next-like-this)
                             ("C-<" . mc/mark-previous-like-this)))

(my/use-package-basic tempel-collection
                      :after tempel)

(my/use-package-basic edit-indirect
                      :defer t)

;;

;; doman specific
;; i can pass :ensure t to install packages, :config or :init blocks for custom setup.
;; do check hindent, flycheck-haskell, ac-haskell-process
(my/setup-package-with-hooks env
                             :ensure nil
                             :config
                             (setenv "EMACS_SOCKET_NAME" (expand-file-name server-name server-socket-dir))
                             (setenv "EDITOR" "emacsclient")
                             (setenv "VISUAL" "emacsclient"))

(my/setup-package-with-hooks dired-subtree
                             :after dired
                             :bind (:map dired-mode-map ([?\t] . dired-subtree-toggle)))

(my/setup-package-with-hooks dired-hide-dotfiles
                             :bind (:map dired-mode-map ("." . dired-hide-dotfiles-mode))
                             :hook (dired-mode . dired-hide-dotfiles-mode))

(my/setup-package-with-hooks forge
                             :after magit
                             :commands (forge-pull)
                             :custom
                             (forge-alist '(("github.com" "api.github.com" "github.com" forge-github-repository)
                                            ("gitlab.com" "gitlab.com/api/v4" "gitlab.com" forge-gitlab-repository)
                                            ("git.sr.ht" nil "git.sr.ht" forge-srht-repository)))
                             :config
                             (setq gitlab.com "xameer")
                             (advice-add 'magit :after (lambda (&rest _args) (call-interactively #'forge-pull))))

(my/setup-package-with-hooks w3m
                             :init
                             (setenv "PATH" (concat (getenv "PATH") ":/usr/local/bin"))
                             (setq exec-path (append exec-path '("/usr/local/bin")))
                             (autoload 'w3m-browse-url "w3m")
                             (global-set-key "\C-xm" 'browse-url-at-point)
                             (setq w3m-use-cookies t)
                             (setq w3m-default-display-inline-images t))

(my/setup-package-with-hooks emms
                             :config
                             (require 'emms-setup)
                             (require 'emms-mpris)
                             (emms-all)
                             (emms-default-players)
                             (emms-mpris-enable)
                             :custom (emms-browser-covers #'emms-browser-cache-thumbnail-async)
                             :bind
                             (("C-c w m b" . emms-browser)
                              ("C-c w m e" . emms)
                              ("C-c w m p" . emms-play-playlist)
                              ("<XF86AudioPrev>" . emms-previous)
                              ("<XF86AudioNext>" . emms-next)
                              ("<XF86AudioPlay>" . emms-pause)))

(my/setup-package-with-hooks counsel-dash
                             :after (counsel eww)
                             :requires eww
                             :config
                             (add-hook 'python-mode-hook (lambda () (setq-local counsel-dash-docsets '("Python"))))
                             :custom (counsel-dash-browser-func 'eww-browse-url))

(my/setup-package-with-hooks eww
                             :ensure-system-package gzip
                             :if (and (not window-system) (not (string-equal (getenv "TERM_PROGRAM") "xterm")))
                             :commands (eww-browse-url eww-reload)
                             :init (setq browse-url-browser-function 'eww-browse-url)
                             :config
                             (add-hook 'eww-mode-hook
                                       (lambda ()
                                         (add-hook 'text-scale-mode-hook (lambda (&rest _) (eww-reload t)) nil t)
                                         (add-hook 'window-size-change-functions (lambda (&rest _) (eww-reload t)) nil t))))

(my/setup-package-with-hooks tmux-pane
                             :config (tmux-pane-mode))

(my/setup-package-with-hooks hledger-mode
                             :after htmlize
                             :mode ("\\.journal\\'" "\\.hledger\\'")
                             :commands hledger-enable-reporting
                             :preface
                             (defun hledger/next-entry () (interactive) (hledger-next-or-new-entry) (hledger-pulse-momentary-current-entry))
                             (defface hledger-warning-face '(((((background dark)) :background "Red" :foreground "White") (((background light)) :background "Red" :foreground "White") (t :inverse-video t))) "Face for warning" :group 'hledger)
                             (defun hledger/prev-entry () (interactive) (hledger-backward-entry) (hledger-pulse-momentary-current-entry))
                             :bind (("C-c j" . hledger-run-command)
                                    :map hledger-mode-map
                                    ("C-c e" . hledger-jentry)
                                    ("M-p" . hledger/prev-entry)
                                    ("M-n" . hledger/next-entry))
                             :init
                             (setq hledger-jfile (expand-file-name "~/miscellany/personal/finance/accounting.journal")
                                   hledger-email-secrets-file (expand-file-name "secrets.el" emacs-assets-directory))
                             (setq hledger-show-expanded-report nil)
                             (when (boundp 'my-hledger-service-fetch-url)
                               (setq hledger-service-fetch-url my-hledger-service-fetch-url))
                             :config
                             (add-hook 'hledger-view-mode-hook #'hl-line-mode)
                             (add-hook 'hledger-view-mode-hook #'center-text-for-reading)
                             (add-hook 'hledger-view-mode-hook (lambda ()
                                                                 (run-with-timer 1 nil
                                                                                 (lambda ()
                                                                                   (when (equal hledger-last-run-command "balancesheet")
                                                                                     (highlight-regexp "^.*\\(savings\\|cash\\).*$")
                                                                                     (highlight-regexp "^.*credit-card.*$" 'hledger-warning-face))))))
                             (add-hook 'hledger-mode-hook
                                       (lambda ()
                                         (make-local-variable 'company-backends)
                                         (add-to-list 'company-backends 'hledger-company))))

(my/setup-package-with-hooks hledger-input
                             :bind (("C-c e" . hledger-capture)
                                    :map hledger-input-mode-map
                                    ("C-c C-b" . popup-balance-at-point))
                             :preface
                             (defun popup-balance-at-point ()
                               "Show balance for account at point in a popup."
                               (interactive)
                               (if-let ((account (thing-at-point 'hledger-account)))
                                   (message (hledger-shell-command-to-string (format " balance -N %s " account)))
                                 (message "No account at point")))

                             :config
                             (setq hledger-input-buffer-height 20)
                             (add-hook 'hledger-input-post-commit-hook #'hledger-show-new-balances)
                             (add-hook 'hledger-input-mode-hook #'auto-fill-mode)
                             (add-hook 'hledger-input-mode-hook (lambda ()
                                                                  (make-local-variable 'company-idle-delay)
                                                                  (setq-local company-idle-delay 0.1))))

(my/setup-package-with-hooks flymake-hledger
                             :after (ledger-mode flymake)
                             :hook ((ledger-mode . flymake-hledger-enable))
                             :custom
                             (flymake-show-diagnostics-at-end-of-line t)
                             (flymake-suppress-zero-counters t)
                             (flymake-hledger-checks '("accounts" "commodities" "balancednoautoconversion" "ordereddates")))

(my/setup-package-with-hooks ledger-mode
                             :config
                             (add-to-list 'org-capture-templates '("l" "Ledger") t)
                             (add-to-list 'org-capture-templates '("lb" "Bank" plain (file "~/Dropbox/org/ledger/journal.dat")
                                                                   "%(org-read-date) %^{Payee}\n\tExpenses:%^{Account}  %^{Ammount} UAH\n\tKredo" :empty-lines 1 :immediate-finish t))
                             (add-to-list 'org-capture-templates '("lc" "Cash" plain (file "~/Dropbox/org/ledger/journal.dat")
                                                                   "%(org-read-date) * %^{Payee}\n\tExpenses:%^{Account}  %^{Amount} UAH\n\tCash" :empty-lines 1 :immediate-finish t))
                             :hook (ledger-mode . (lambda ()
                                                    (setq-local indent-line-function #'ledger-indent-line)
                                                    (setq-local indent-region-function 'ledger-post-align-postings)))
                             :custom
                             (ledger-reconcile-default-commodity nil)
                             (ledger-reports
                              '(("this month budget" "ledger budget expenses -p \"this month\" -X UAH")
                                ("last-month-balance" "ledger [[ledger-mode-flags]] -f ~/Dropbox/org/ledger/ledger.dat --monthly bal ^expenses -X UAH -p \"last month\"")
                                ("last-month-expenses" "ledger [[ledger-mode-flags]] -f ~/Dropbox/org/ledger/ledger.dat reg ^expenses -X UAH -p \"last month\" --monthly")
                                ("bal" "%(binary) -f %(ledger-file) bal")
                                ("reg" "%(binary) -f %(ledger-file) reg")
                                ("payee" "%(binary) -f %(ledger-file) reg @%(payee)")
                                ("account" "%(binary) -f %(ledger-file) reg %(account)"))))

(my/setup-package-with-hooks org-capture
                             :bind (:map mode-specific-map ("o c" . org-capture)))

(my/setup-package-with-hooks jupyter
                             :ensure t
                             :defer t
                             :init
                             (setq org-babel-default-header-args:jupyter-python
                                   '((:async . "yes")
                                     (:session . "py")
                                     (:kernel . "python3")))
                             :commands (jupyter-run-server-repl jupyter-run-repl jupyter-server-list-kernels))

(my/setup-package-with-hooks org-protocol
                             :demand t
                             :config
                             (add-to-list 'org-capture-templates
                                          '("j" "Protocol" entry (file "")
                                            "* TODO %?[[%:link][%:description]] %U\n%i\n" :prepend t))
                             (add-to-list 'org-capture-templates
                                          '("L" "Protocol Link" entry (file "")
                                            "* TODO %?[[%:link][%:description]] %U\n" :prepend t)))

(my/setup-package-with-hooks org-download
                             :after org
                             :custom (org-download-screenshot-method "xclip -selection clipboard -t image/png -o > '%s'")
                             :config
                             (add-hook 'dired-mode-hook #'org-download-enable)
                             :bind (:map org-mode-map
                                         (("s-Y" . org-download-screenshot)
                                          ("s-y" . org-download-yank))))

(my/setup-package-with-hooks org-attach-screenshot
                             :bind ("<f6> s" . org-attach-screenshot)
                             :config
                             (setq org-attach-screenshot-dirfunction
                                   (lambda ()
                                     (progn (cl-assert (buffer-file-name))
                                            (concat (file-name-sans-extension (buffer-file-name))
                                                    "-att")))
                                   org-attach-screenshot-command-line "gnome-screenshot -a -f %f"))

(my/setup-package-with-hooks xclip
                             :config
                             (setq xclip-program "wl-copy")
                             (setq xclip-select-enable-clipboard t)
                             (setq xclip-mode t)
                             (setq xclip-method 'wl-copy))

(my/setup-package-with-hooks magit
                             :config
                             (transient-append-suffix 'magit-push "-F"
                               '(1 "-m" "Create Merge Request" "--push-option=merge_request.create"))
                             (global-set-key (kbd "C-x g") 'magit-status)
                             (magit-auto-revert-mode))

(my/setup-package-with-hooks vertico-directory
                             :after vertico
                             :ensure nil
                             :bind (:map vertico-map
                                         ("RET" . vertico-directory-enter)
                                         ("DEL" . vertico-directory-delete-char)
                                         ("M-DEL" . vertico-directory-delete-word))
                             :hook (rfn-eshadow-update-overlay . vertico-directory-tidy))

(my/setup-package-with-hooks orderless
                             :custom
                             (completion-styles '(orderless basic))
                             (completion-category-defaults nil)
                             (completion-category-overrides '((file (styles partial-completion)))))

(my/setup-package-with-hooks align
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
                                            (modes quote (haskell-mode literate-haskell-mode)))))

(my/setup-package-with-hooks embark
                             :config
                             (keymap-set vertico-map "M-e" 'embark-export)
                             (use-package embark-consult))

(my/setup-package-with-hooks avy
                             :bind (("M-g d" . avy-goto-char-timer)
                                    ("M-g l" . avy-goto-line)))

(my/setup-package-with-hooks reformatter
                             :config
                             (reformatter-define deno-format-html
                               :program "deno"
                               :args '("fmt" "--ext" "html" "-"))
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
                                      local-minor-modes))))

(my/setup-package-with-hooks whitespace
                             :diminish whitespace-mode
                             :custom (whitespace-style '(face trailing tabs empty space-after-tab space-before-tab tab-mark))
                             :config
                             (add-hook 'prog-mode-hook 'whitespace-mode))

(my/setup-package-with-hooks shr
                             :defer t
                             :config
                             (setq shr-width 120)
                             (setq shr-external-browser 'eww-browse-url)
                             (setq shr-color-visible-luminance-min 80))

(my/setup-package-with-hooks terraform-mode
                             :ensure t
                             :defer t)

(my/setup-package-with-hooks outline-indent
                             :ensure t
                             :defer t
                             :commands outline-indent-minor-mode
                             :hook ((yaml-mode . outline-indent-minor-mode)
                                    (yaml-ts-mode . outline-indent-minor-mode)
                                    (python-mode . outline-indent-minor-mode)
                                    (python-ts-mode . outline-indent-minor-mode))
                             :custom (outline-indent-ellipsis " \u25bc "))

(my/setup-package-with-hooks nix-haskell-mode
                             :hook (haskell-mode . nix-haskell-mode))

(my/setup-package-with-hooks go-mode
                             :config
                             (add-hook 'before-save-hook #'gofmt-before-save))

(my/setup-package-with-hooks python
                             :after pylint
                             :ensure t
                             :mode ("\\.py\\'" . python-mode)
                             :config
                             (add-hook 'python-mode-hook 'format-all-mode)
                             (setq python-shell-interpreter "python3"))

(my/setup-package-with-hooks micromamba
                             :ensure nil)

(my/setup-package-with-hooks lsp-metals
                             :ensure t
                             :custom (lsp-metals-enable-semantic-highlighting t)
                             :hook (scala-mode . lsp))

(my/setup-package-with-hooks company
                             :ensure t
                             :hook ((haskell-mode . company-mode)
                                    (python-mode . company-mode)
                                    (rust-mode . company-mode)
                                    (haskell-interactive-mode . company-mode)))

(my/setup-package-with-hooks eglot
                             :ensure t
                             :after (vterm)
                             :hook ((python-mode . eglot-ensure)
                                    (rust-mode . eglot-ensure)
                                    (haskell-mode . eglot-ensure)
                                    (markdown-mode . eglot-ensure)
                                    )
                             ;; check for conflicts
                             ;;:bind (\"C-c e\" . eglot)
                             :commands eglot
                             :config
                             (message \"Eglot loaded\"))

(my/setup-package-with-hooks with-editor
                             :after (vterm)
                             :init
                             (progn
                               (add-hook 'shell-mode-hook  'with-editor-export-editor)
                               (add-hook 'eshell-mode-hook 'with-editor-export-editor)
                               (add-hook 'vterm-mode-hook 'with-editor-export-editor)))
(my/setup-package-with-hooks magit-todos
                             :after magit
                             :config
                             (magit-todos-mode 1))

(my/setup-package-with-hooks embark-consult
                             :ensure t
                             :hook (embark-collect-mode . consult-preview-at-point-mode))

(my/setup-package-with-hooks remind-bindings
                             :hook (after-init . remind-bindings-initialise)
                             :bind (("C-c C-d" . remind-bindings-togglebuffer)
                                    ("C-c M-d" . remind-bindings-specific-mode)))

(my/setup-package-with-hooks default-text-scale
                             :ensure t
                             :config
                             (setq default-text-scale-amount 12)
                             :bind (("M-+" . default-text-scale-increase)
                                    ("M-_" . default-text-scale-decrease)))

(my/setup-package-with-hooks yasnippet
                             :custom (yas-prompt-functions '(yas-ido-prompt))
                             :config
                             (use-package yasnippet-snippets)
                             (yas-global-mode t)
                             (add-to-list #'yas-snippet-dirs (locate-user-emacs-file "snippets"))
                             (yas-reload-all))

(my/setup-package-with-hooks yankpad
                             :ensure t
                             :defer 10
                             :init (setq yankpad-file "~/org/yankpad.org"))

(my/setup-package-with-hooks dash
                             :ensure t
                             :config
                             (setq dash-default-browser "eww"))

(my/setup-package-with-hooks rg
                             :ensure t
                             :ensure-system-package rg
                             )

(my/setup-package-with-hooks rx
                             :ensure nil
                             :defer t)

(my/setup-package-with-hooks dired
                             :bind ("C-x C-j" . dired-jump)
                             :config
                             (use-package dired-x
                               :init (setq-default dired-omit-files-p t)
                               :config (add-to-list 'dired-omit-extensions ".DS_Store"))
                             (customize-set-variable 'diredp-hide-details-initially-flag nil)
                             (use-package dired-aux
                               :init (use-package dired-async :ensure t))
                             (put 'dired-find-alternate-file 'disabled nil)
                             (setq ls-lisp-dirs-first t
                                   dired-recursive-copies 'always
                                   dired-recursive-deletes 'always
                                   dired-dwim-target t
                                   dired-ls-F-marks-symlinks t
                                   delete-by-moving-to-trash t
                                   global-auto-revert-non-file-buffers nil
                                   wdired-allow-to-change-permissions t))
(autoload 'dired-async-mode "dired-async.el" nil t)
(dired-async-mode 1)
(my/setup-package-with-hooks dired-rsync
                             :bind (:map dired-mode-map
                                         ("C-c C-r" . dired-rsync)))

(my/setup-package-with-hooks dired-rsync-transient
                             :bind (:map dired-mode-map
                                         ("C-c C-x" . dired-rsync-transient)))

;; Note: The asynchronous backup hook and advice are not part of use-package config,
;; so they remain as manual hooks/advice in your Emacs config.

(my/setup-package-with-hooks dired-narrow
                             :ensure t)

(my/setup-package-with-hooks dired-collapse
                             :ensure t
                             :init (add-hook 'dired-mode-hook 'dired-collapse-mode))
(my/setup-package-with-hooks load-bash-alias
                             :ensure t
                             :config
                             (setq load-bash-alias-bashrc-file "~/.bashrc")
                             (setq load-bash-alias-exclude-aliases-regexp "^alias magit\\|^alias oc"))

(my/setup-package-with-hooks nix-mode
                             :ensure-system-package nixfmt
                             ;; :init (exec-path-from-shell-initialize) ;; Uncomment if needed
                             )

(my/setup-package-with-hooks nixpkgs-fmt
                             :ensure-system-package nixpkgs-fmt
                             :hook (nix-mode . nixpkgs-fmt-on-save-mode)
                             ;; :init (exec-path-from-shell-initialize) ;; Uncomment if needed
                             )

(defvar my-nix-format-on-save t
  "Format nix buffers on save")

(my/setup-package-with-hooks editorconfig
                             :init (setq editorconfig-lisp-use-default-indent t)
                             :demand t
                             :custom (editorconfig-trim-whitespaces-mode 'ws-butler-mode)
                             :config (editorconfig-mode 1))
(my/setup-package-with-hooks format-all
                             :defer 10
                             :hook (prog-mode-hook . format-all-ensure-formatter)
                             :init
                             (advice-add 'format-all-ensure-formatter :around #'quiet)
                             (defun turn-off-format-all-mode ()
                               (when format-all-mode
                                 (format-all-mode -1)))
                             :config (setq format-all-show-errors nil))

(my/setup-package-with-hooks ormolu
                             :hook (haskell-mode . ormolu-format-on-save-mode)
                             :bind (:map haskell-mode-map
                                         ("C-c r" . ormolu-format-buffer)))

(my/setup-package-with-hooks apheleia
                             :defer 11
                             :hook (prog-mode-hook . apheleia-mode)
                             :init
                             (setf (alist-get 'shfmt apheleia-formatters)
                                   '("shfmt"))
                             (setq apheleia-formatters
                                   (append apheleia-formatters '((nixpkgs-fmt "nixpkgs-fmt")
                                                                 (prettier-gotmpl ("prettier" "--stdin-filepath" filepath
                                                                                   "--parser=go-template"
                                                                                   (apheleia-formatters-js-indent "--use-tabs" "--tab-width"))))))
                             (setf (alist-get 'go-ts-mode apheleia-mode-alist)
                                   '(goimports))
                             (setq apheleia-mode-alist (append apheleia-mode-alist '((nix-ts-mode . nixpkgs-fmt)
                                                                                     (nix-mode . nixpkgs-fmt)
                                                                                     (yaml-mode . yamlfmt)
                                                                                     (rust-mode . rustfmt)
                                                                                     (go-ts-mode . prettier-gotmpl))))
                             (add-hook 'apheleia-mode-hook #'turn-off-format-all-mode)
                             :config (apheleia-global-mode +1))
(my/setup-package-with-hooks markdown-mode
                             :init
                             (add-hook #'markdown-mode-hook 'eglot-ensure)
                             :mode (("README\\.md\\'" . gfm-mode)
                                    ("\\.md\\'" . markdown-mode)
                                    ("\\.markdown\\'" . markdown-mode))
                             :hook ((markdown-mode . lsp)
                                    (markdown-mode . nb/markdown-unhighlight)
                                    (markdown-mode . abbrev-mode))
                             :config
                             (require 'lsp-marksman)
                             (add-to-list 'eglot-server-programs
                                          '(markdown-mode . ("harper-ls" "-s")))

                             (add-to-list 'auto-mode-alist '("\\.text\\'" . markdown-mode))
                             (add-to-list 'auto-mode-alist '("\\.markdown\\'" . markdown-mode))
                             (add-to-list 'auto-mode-alist '("\\.md\\'" . markdown-mode))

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

                             (defun nb/markdown-unhighlight ()
                               "Enable markdown concealing"
                               (interactive)
                               (markdown-toggle-markup-hiding 'toggle)
                               (font-lock-add-keywords nil '((nb/unhide-current-line)) t)
                               (add-hook 'post-command-hook #'nb/refontify-on-linemove nil t))

                             :custom-face
                             (markdown-header-delimiter-face ((t (:foreground "#616161" :height 0.9))))
                             (markdown-header-face-1 ((t (:height 1.6 :foreground "#A3BE8C" :weight extra-bold :inherit markdown-header-face))))
                             (markdown-header-face-2 ((t (:height 1.4 :foreground "#EBCB8B" :weight extra-bold :inherit markdown-header-face))))
                             (markdown-header-face-3 ((t (:height 1.2 :foreground "#D08770" :weight extra-bold :inherit markdown-header-face))))
                             (markdown-header-face-4 ((t (:height 1.15 :foreground "#BF616A" :weight bold :inherit markdown-header-face))))
                             (markdown-header-face-5 ((t (:height 1.1 :foreground "#b48ead" :weight bold :inherit markdown-header-face))))
                             (markdown-header-face-6 ((t (:height 1.05 :foreground "#5e81ac" :weight semi-bold :inherit markdown-header-face))))

                             :bind (:map markdown-mode-map
                                         ("M-p" . backward-paragraph)
                                         ("M-n" . forward-paragraph)))

(my/setup-package-with-hooks project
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
                                     (project-vc-dir "vc")
                                     (project-vc-extra-root-markers '("package.json"
                                                                      "*.cabal"
                                                                      "*.yaml"
                                                                      "*.toml"
                                                                      "requirements.txt"
                                                                      "autogen.sh"))))
                             :bind (:map project-prefix-map
                                         ("t" . my/project-vterm)
                                         ("d" . project-dired)
                                         ("s" . consult-ripgrep)
                                         ("D" . my/project-edit-dir-local-variable)
                                         ("n" . my/navigate-to-projects)))


(my/setup-package-with-hooks lsp-dart
                             :hook (dart-mode . lsp)
                             :bind (:map lsp-mode
                                         ("C-M-x" . lsp-dart-dap-flutter-hot-reload)))

(my/setup-package-with-hooks company-org-block
                             :ensure t
                             :custom
                             (company-org-block-edit-style 'auto) ;; 'auto, 'prompt, or 'inline
                             :hook ((org-mode . (lambda ()
                                                  (setq-local company-backends '(company-org-block))
                                                  (company-mode +1)))))
(my/setup-package-with-hooks lua-mode
                             :ensure t
                             :defer t
                             :mode "\\.lua\\'")
;; ob-racket too
(require 'dr-racket-like-unicode)
(my/setup-package-with-hooks flymake-racket
                             :ensure t
                             :commands (flymake-racket-add-hook)
                             :init
                             (add-hook 'scheme-mode-hook #'flymake-racket-add-hook)
                             (add-hook 'racket-mode-hook #'flymake-racket-add-hook))
(require 'flymake-python-pyflakes)
;; (add-hook 'python-mode-hook 'flymake-python-pyflakes-load)

(my/setup-package-with-hooks racket-mode
                             :ensure t
                             :mode "\\.rkt[dl]?\\'"
                             :hook (racket-repl-mode . electric-pair-local-mode)
                             :config
                             (set-face-attribute 'racket-debug-break-face nil :background (face-attribute 'error :foreground) :foreground (face-attribute 'default :background))
                             (set-face-attribute 'racket-debug-result-face nil :foreground (face-attribute 'font-lock-comment-face :foreground) :box nil)
                             (set-face-attribute 'racket-debug-locals-face nil :foreground (face-attribute 'font-lock-comment-face :foreground) :box nil)
                             (set-face-attribute 'racket-selfeval-face nil :foreground (face-attribute 'default :foreground))

                             )

(my/setup-package-with-hooks telega
                             :commands telega
                             :config
                             (setq telega-use-tracking-for '(or unmuted mention)
                                   telega-completing-read-function #'completing-read
                                   telega-msg-rainbow-title t
                                   telega-chat-fill-column 75)

                             (my/setup-package-with-hooks ement
                                                          :commands ement-connect
                                                          :custom
                                                          (ement-notify-dbus-p nil)
                                                          (ement-sessions-file "~/.cache/ement.el")
                                                          (ement-room-list-default-keys
                                                           '(((membership :status 'invite))
                                                             ((membership :status 'leave))
                                                             (favourite)
                                                             (low-priority)
                                                             (unread)
                                                             (people)
                                                             freshness)))

                             (my/setup-package-with-hooks torrent-mode
                                                          :mode ("\\.torrent\\'" . torrent-mode))

                             (my/setup-package-with-hooks aria2
                                                          :custom (aria2-start-rpc-server t))

                             (defun torrent-do-download-selected (dest-dir)
                               "Download ARG entries."
                               (interactive
                                (list (read-directory-name "Directory: "
                                                           (or (dired-dwim-target-directory)
                                                               aria2-download-directory)
                                                           nil t))
                                'torrent-mode)
                               (with-current-buffer (get-buffer-create aria2-list-buffer-name)
                                 (aria2-mode))
                               (addTorrent aria2--cc original-buffer-file-name
                                           :select-file (seq-map #'car (tablist-get-marked-items))
                                           :dir (expand-file-name dest-dir)))

                             (my/setup-package-with-hooks pdf-tools
                                                          :init (pdf-loader-install))

                             (my/setup-package-with-hooks org-contacts
                                                          :ensure nil
                                                          :after org
                                                          :custom (org-contacts-files '("~/org/contacts.org")))


                             (my/setup-package-with-hooks writegood-mode
                                                          :ensure t
                                                          :config
                                                          (require 'writegood-mode)
                                                          (writegood-weasels-turn-on)
                                                          (writegood-passive-voice-turn-on)
                                                          (writegood-duplicates-turn-on)
                                                          (add-hook 'text-mode-hook 'writegood-mode))
                             (my/setup-package-with-hooks web-mode
                                                          :ensure t
                                                          :config
                                                          (add-to-list 'auto-mode-alist '("\\.html$" . web-mode))
                                                          (add-to-list 'auto-mode-alist '("\\.html?\\'" . web-mode))
                                                          (setq web-mode-ac-sources-alist
                                                                '(("css" . (ac-source-css-property))
                                                                  ("html" . (ac-source-words-in-buffer ac-source-abbrev))))
                                                          (setq web-mode-enable-auto-closing t)
                                                          (setq web-mode-enable-auto-quoting t))
                             (my/setup-package-with-hooks eglot
                                                          :ensure t
                                                          :defer t
                                                          :hook ((python-mode . eglot-ensure)
                                                                 (rust-mode . eglot-ensure)
                                                                 (haskell-mode . eglot-ensure))
                                                          :config
                                                          (add-to-list 'eglot-server-programs '(haskell-mode . start-hls))
                                                          (add-to-list 'eglot-server-programs
                                                                       '(rust-ts-mode . start-rust-analyzer))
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
                             (my/setup-package-with-hooks org
                                                          :hook ((org-babel-after-execute . org-redisplay-inline-images))
                                                          :bind (("C-c a" . org-agenda)
                                                                 :map org-mode-map
                                                                 ("C-c l" . org-store-link))
                                                          :custom-face
                                                          (org-block ((t (:extend t))))
                                                          (org-block-begin-line ((t (:slant unspecified :weight normal :background unspecified :inherit (org-block shadow) :extend t))))
                                                          (org-block-end-line ((t (:slant unspecified :weight normal :background unspecified :inherit org-block-begin-line :extend t))))
                                                          (org-drawer ((t (:foreground unspecified :inherit shadow))))
                                                          :custom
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
                                                          (org-tags-column -120)
                                                          (org-startup-folded 'content)
                                                          (org-highlight-latex-and-related '(latex))
                                                          (org-preview-latex-default-process 'dvisvgm)
                                                          (org-src-fontify-natively t)
                                                          (org-preview-latex-image-directory ".ltximg/")
                                                          (org-confirm-babel-evaluate nil)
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
                                                          (setq org-ellipsis "\u2935")
                                                          (setq org-use-fast-todo-selection t)
                                                          (require 'org-capture)
                                                          (global-set-key (kbd "C-c c") 'org-capture)
                                                          (setq-default
                                                           org-refile-targets '((org-agenda-files :maxlevel . 1))
                                                           org-refile-use-outline-path t
                                                           org-outline-path-complete-in-steps nil)
                                                          (require 'org-agenda)
                                                          (setq-default
                                                           org-agenda-start-on-weekday nil
                                                           org-agenda-dim-blocked-tasks nil
                                                           org-agenda-compact-blocks t)
                                                          (defun org-babel-edit-prep:emacs-lisp (_)
                                                            "Setup Emacs Lisp buffer for Org Babel."
                                                            (setq lexical-binding t))
                                                          (unless (version<= org-version "9.1.9")
                                                            (add-to-list 'org-modules 'org-tempo)))

                             (my/setup-package-with-hooks async
                                                          :init
                                                          (dired-async-mode 1)
                                                          :config
                                                          (async-bytecomp-package-mode 1)
                                                          (add-to-list 'display-buffer-alist
                                                                       '("*Async Shell Command*" display-buffer-no-window (nil))))




                             (my/setup-package-with-hooks mastodon
                                                          :ensure t
                                                          :config (mastodon-discover)
                                                          :custom
                                                          (mastodon-instance-url "https://mathstodon.xyz")
                                                          (mastodon-active-user "xameer")

                                                          )
                             (my/setup-package-with-hooks window-purpose
                                                          :config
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

                                                          (purpose-compile-user-configuration))

                             (my/setup-package-with-hooks text-mode
                                                          :ensure nil
                                                          :mode ("\\`\\(README\\|CHANGELOG\\|COPYING\\|LICENSE\\)\\'")
                                                          :hook
                                                          ((text-mode . turn-on-auto-fill)
                                                           (prog-mode . (lambda () (setq-local sentence-end-double-space t))))
                                                          :config
                                                          (setq sentence-end-double-space nil)
                                                          (setq sentence-end-without-period nil)
                                                          (setq colon-double-space nil)
                                                          (setq use-hard-newlines nil)
                                                          (setq adaptive-fill-mode t))



                             (my/setup-package-with-hooks emojify
                                                          :hook (after-init . global-emojify-mode))

                             (my/setup-package-with-hooks oauth2)
                             (use-package crdt
                               :ensure t)
                             (my/setup-package-with-hooks eshell
                                                          :commands (eshell eshell-exec-visual)
                                                          :init
                                                          (when (eq system-type 'gnu/linux)
                                                            (defun my/nixos-clean ()
                                                              (interactive)
                                                              (eshell-exec-visual "sudo" "nix develop -j 50 .#dot" "dot-clean")))
                                                          (when (eq system-type 'darwin)
                                                            (defun my/darwin-rebuild ()
                                                              (interactive)
                                                              (eshell-exec-visual "darwin-rebuild" "switch" "--flake" my/dotfiles-directory)))
                                                          :config
                                                          (require 'em-term)
                                                          (with-eval-after-load 'em-term
                                                            (add-to-list 'eshell-visual-commands "nethack")
                                                            (setq eshell-destroy-buffer-when-process-dies t)))

                             (my/setup-package-with-hooks eshell-vterm
                                                          :demand t
                                                          :after eshell
                                                          :config (eshell-vterm-mode))

                             (my/setup-package-with-hooks ansi-term
                                                          :commands ansi-term
                                                          :config nil)

                             (setq tramp-default-user (getenv "USER")
                                   tramp-verbose 6
                                   tramp-ssh-controlmaster-options
                                   "-o ControlMaster=auto -o ControlPath='tramp.%%C' -o ControlPersist=no")

                             (my/setup-package-with-hooks vterm
                                                          :ensure t
                                                          :commands vterm
                                                          :custom (vterm-shell (if (eq system-type 'gnu/linux) "zsh" "bash"))
                                                          :config
                                                          (setq term-prompt-regexp "^[^#$%>\n]*[#$%>] *"
                                                                vterm-max-scrollback 10000)
                                                          (dotimes (fkey 12)
                                                            (define-key vterm-mode-map (kbd (format "<f%d>" (1+ fkey))) nil))
                                                          (define-key vterm-mode-map (kbd "C-p") nil)
                                                          (define-key vterm-mode-map (kbd "M-`") nil)
                                                          (setq vterm-tramp-shells '(("docker" "/bin/sh")
                                                                                     ("ssh" "/bin/bash")
                                                                                     ("sshx" "/bin/bash")))
                                                          :hook (vterm-mode . goto-address-mode)
                                                          :bind ("C-c t" . vterm))

                             (my/setup-package-with-hooks vterm-toggle
                                                          :after vterm
                                                          :demand t
                                                          :bind (:map vterm-mode-map
                                                                      ("<escape>" . vterm-send-C-c)
                                                                      ("M-T" . vterm-toggle)
                                                                      ("M-R" . vterm-toggle-cd)
                                                                      ("M-n" . vterm-toggle-forward)
                                                                      ("M-p" . vterm-toggle-backward))
                                                          (:map global-map
                                                                ("M-T" . vterm-toggle)
                                                                ("M-R" . vterm-toggle-cd))
                                                          :config
                                                          (define-key vterm-mode-map (kbd "M-T") 'vterm-toggle)
                                                          (define-key vterm-mode-map (kbd "M-R") 'vterm-toggle-cd)
                                                          (setq vterm-toggle-scope 'dedicated
                                                                vterm-toggle-project-root t
                                                                vterm-toggle-cd-auto-create-buffer nil
                                                                vterm-toggle-reset-window-configration-after-exit t
                                                                vterm-toggle-fullscreen-p nil
                                                                vterm-toggle-hide-method 'bury-all-vterm-buffer)
                                                          (add-to-list 'display-buffer-alist
                                                                       '((lambda (buffer-or-name _)
                                                                           (let ((buffer (get-buffer buffer-or-name)))
                                                                             (with-current-buffer buffer
                                                                               (or (equal major-mode 'vterm-mode)
                                                                                   (string-prefix-p vterm-buffer-name (buffer-name buffer))))))
                                                                         (display-buffer-reuse-window display-buffer-in-direction)
                                                                         (direction . bottom)
                                                                         (dedicated . t)
                                                                         (reusable-frames . visible)
                                                                         (window-height . 0.3)
                                                                         (window-width . 0.3))))
                             (my/setup-package-with-hooks direnv
                                                          :after exec-path-from-shell
                                                          :if (executable-find "direnv")
                                                          :hook (after-init . direnv-mode)
                                                          :init
                                                          (setq direnv-show-paths-in-summary nil
                                                                direnv-always-show-summary nil)
                                                          :config
                                                          (add-hook 'prog-mode-hook #'direnv--maybe-update-environment)
                                                          (direnv-mode 1)
                                                          (add-to-list 'warning-suppress-types '(direnv)))

                             (my/setup-package-with-hooks envrc
                                                          :defer t
                                                          :init (envrc-global-mode))


                             (my/setup-package-with-hooks erc
                                                          :custom
                                                          (erc-autojoin-channels-alist '(("freenode.net" "#elvish" "#hammerspoon" "#org-mode")))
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
                                                          (erc-track-exclude-types '("JOIN" "MODE" "NICK" "PART" "QUIT" "324" "329" "332" "333" "353" "477"))
                                                          :config
                                                          (add-to-list 'erc-modules 'notifications)
                                                          (add-to-list 'erc-modules 'spelling)
                                                          (erc-services-mode 1)
                                                          (erc-update-modules))

                             (my/setup-package-with-hooks env
                                                          :ensure nil
                                                          :config
                                                          (setenv "EMACS_SOCKET_NAME" (expand-file-name server-name server-socket-dir))
                                                          (setenv "EDITOR" "emacsclient")
                                                          (setenv "VISUAL" "emacsclient"))

                             (my/setup-package-with-hooks dired-subtree
                                                          :after dired
                                                          :bind (:map dired-mode-map ([?\t] . dired-subtree-toggle)))

                             (my/setup-package-with-hooks dired-hide-dotfiles
                                                          :bind (:map dired-mode-map ("." . dired-hide-dotfiles-mode))
                                                          :hook (dired-mode . dired-hide-dotfiles-mode))

                             (my/setup-package-with-hooks forge
                                                          :after magit
                                                          :commands (forge-pull)
                                                          :custom
                                                          (forge-alist '(("github.com" "api.github.com" "github.com" forge-github-repository)
                                                                         ("gitlab.com" "gitlab.com/api/v4" "gitlab.com" forge-gitlab-repository)
                                                                         ("git.sr.ht" nil "git.sr.ht" forge-srht-repository)))
                                                          :config
                                                          (setq gitlab.com "xameer")
                                                          (advice-add 'magit :after (lambda (&rest _args) (call-interactively #'forge-pull))))

                             (my/setup-package-with-hooks w3m
                                                          :init
                                                          (setenv "PATH" (concat (getenv "PATH") ":/usr/local/bin"))
                                                          (setq exec-path (append exec-path '("/usr/local/bin")))
                                                          (autoload 'w3m-browse-url "w3m")
                                                          (global-set-key "\C-xm" 'browse-url-at-point)
                                                          (setq w3m-use-cookies t)
                                                          (setq w3m-default-display-inline-images t))

                             (my/setup-package-with-hooks emms
                                                          :config
                                                          (require 'emms-setup)
                                                          (require 'emms-mpris)
                                                          (emms-all)
                                                          (emms-default-players)
                                                          (emms-mpris-enable)
                                                          :custom (emms-browser-covers #'emms-browser-cache-thumbnail-async)
                                                          :bind
                                                          (("C-c w m b" . emms-browser)
                                                           ("C-c w m e" . emms)
                                                           ("C-c w m p" . emms-play-playlist)
                                                           ("<XF86AudioPrev>" . emms-previous)
                                                           ("<XF86AudioNext>" . emms-next)
                                                           ("<XF86AudioPlay>" . emms-pause)))

                             (my/setup-package-with-hooks counsel-dash
                                                          :after (counsel eww)
                                                          :requires eww
                                                          :config
                                                          (add-hook 'python-mode-hook (lambda () (setq-local counsel-dash-docsets '("Python"))))
                                                          :custom (counsel-dash-browser-func 'eww-browse-url))

                             (my/setup-package-with-hooks eww
                                                          :ensure-system-package gzip
                                                          :if (and (not window-system) (not (string-equal (getenv "TERM_PROGRAM") "xterm")))
                                                          :commands (eww-browse-url eww-reload)
                                                          :init (setq browse-url-browser-function 'eww-browse-url)
                                                          :config
                                                          (add-hook 'eww-mode-hook
                                                                    (lambda ()
                                                                      (add-hook 'text-scale-mode-hook (lambda (&rest _) (eww-reload t)) nil t)
                                                                      (add-hook 'window-size-change-functions (lambda (&rest _) (eww-reload t)) nil t))))

                             (my/setup-package-with-hooks tmux-pane
                                                          :config (tmux-pane-mode))

                             (my/setup-package-with-hooks hledger-mode
                                                          :after htmlize
                                                          :mode ("\\.journal\\'" "\\.hledger\\'")
                                                          :commands hledger-enable-reporting
                                                          :preface
                                                          (defun hledger/next-entry () (interactive) (hledger-next-or-new-entry) (hledger-pulse-momentary-current-entry))
                                                          (defface hledger-warning-face '(((((background dark)) :background "Red" :foreground "White") (((background light)) :background "Red" :foreground "White") (t :inverse-video t))) "Face for warning" :group 'hledger)
                                                          (defun hledger/prev-entry () (interactive) (hledger-backward-entry) (hledger-pulse-momentary-current-entry))
                                                          :bind (("C-c j" . hledger-run-command)
                                                                 :map hledger-mode-map
                                                                 ("C-c e" . hledger-jentry)
                                                                 ("M-p" . hledger/prev-entry)
                                                                 ("M-n" . hledger/next-entry))
                                                          :init
                                                          (setq hledger-jfile (expand-file-name "~/miscellany/personal/finance/accounting.journal")
                                                                hledger-email-secrets-file (expand-file-name "secrets.el" emacs-assets-directory))
                                                          (setq hledger-show-expanded-report nil)
                                                          (when (boundp 'my-hledger-service-fetch-url)
                                                            (setq hledger-service-fetch-url my-hledger-service-fetch-url))
                                                          :config
                                                          (add-hook 'hledger-view-mode-hook #'hl-line-mode)
                                                          (add-hook 'hledger-view-mode-hook #'center-text-for-reading)
                                                          (add-hook 'hledger-view-mode-hook (lambda ()
                                                                                              (run-with-timer 1 nil
                                                                                                              (lambda ()
                                                                                                                (when (equal hledger-last-run-command "balancesheet")
                                                                                                                  (highlight-regexp "^.*\\(savings\\|cash\\).*$")
                                                                                                                  (highlight-regexp "^.*credit-card.*$" 'hledger-warning-face))))))
                                                          (add-hook 'hledger-mode-hook
                                                                    (lambda ()
                                                                      (make-local-variable 'company-backends)
                                                                      (add-to-list 'company-backends 'hledger-company))))

                             (my/setup-package-with-hooks hledger-input
                                                          :bind (("C-c e" . hledger-capture)
                                                                 :map hledger-input-mode-map
                                                                 ("C-c C-b" . popup-balance-at-point))
                                                          :preface
                                                          (defun popup-balance-at-point ()
                                                            "Show balance for account at point in a popup."
                                                            (interactive)
                                                            (if-let ((account (thing-at-point 'hledger-account)))
                                                                (message (hledger-shell-command-to-string (format " balance -N %s " account)))
                                                              (message "No account at point")))

                                                          :config
                                                          (setq hledger-input-buffer-height 20)
                                                          (add-hook 'hledger-input-post-commit-hook #'hledger-show-new-balances)
                                                          (add-hook 'hledger-input-mode-hook #'auto-fill-mode)
                                                          (add-hook 'hledger-input-mode-hook (lambda ()
                                                                                               (make-local-variable 'company-idle-delay)
                                                                                               (setq-local company-idle-delay 0.1))))

                             (my/setup-package-with-hooks flymake-hledger
                                                          :after (ledger-mode flymake)
                                                          :hook ((ledger-mode . flymake-hledger-enable))
                                                          :custom
                                                          (flymake-show-diagnostics-at-end-of-line t)
                                                          (flymake-suppress-zero-counters t)
                                                          (flymake-hledger-checks '("accounts" "commodities" "balancednoautoconversion" "ordereddates")))

                             (my/setup-package-with-hooks ledger-mode
                                                          :config
                                                          (add-to-list 'org-capture-templates '("l" "Ledger") t)
                                                          (add-to-list 'org-capture-templates '("lb" "Bank" plain (file "~/Dropbox/org/ledger/journal.dat")
                                                                                                "%(org-read-date) %^{Payee}\n\tExpenses:%^{Account}  %^{Ammount} UAH\n\tKredo" :empty-lines 1 :immediate-finish t))
                                                          (add-to-list 'org-capture-templates '("lc" "Cash" plain (file "~/Dropbox/org/ledger/journal.dat")
                                                                                                "%(org-read-date) * %^{Payee}\n\tExpenses:%^{Account}  %^{Amount} UAH\n\tCash" :empty-lines 1 :immediate-finish t))
                                                          :hook (ledger-mode . (lambda ()
                                                                                 (setq-local indent-line-function #'ledger-indent-line)
                                                                                 (setq-local indent-region-function 'ledger-post-align-postings)))
                                                          :custom
                                                          (ledger-reconcile-default-commodity nil)
                                                          (ledger-reports
                                                           '(("this month budget" "ledger budget expenses -p \"this month\" -X UAH")
                                                             ("last-month-balance" "ledger [[ledger-mode-flags]] -f ~/Dropbox/org/ledger/ledger.dat --monthly bal ^expenses -X UAH -p \"last month\"")
                                                             ("last-month-expenses" "ledger [[ledger-mode-flags]] -f ~/Dropbox/org/ledger/ledger.dat reg ^expenses -X UAH -p \"last month\" --monthly")
                                                             ("bal" "%(binary) -f %(ledger-file) bal")
                                                             ("reg" "%(binary) -f %(ledger-file) reg")
                                                             ("payee" "%(binary) -f %(ledger-file) reg @%(payee)")
                                                             ("account" "%(binary) -f %(ledger-file) reg %(account)"))))

                             (my/setup-package-with-hooks org-capture
                                                          :bind (:map mode-specific-map ("o c" . org-capture)))

                             (my/setup-package-with-hooks jupyter
                                                          :ensure t
                                                          :defer t
                                                          :init
                                                          (setq org-babel-default-header-args:jupyter-python
                                                                '((:async . "yes")
                                                                  (:session . "py")
                                                                  (:kernel . "python3")))
                                                          :commands (jupyter-run-server-repl jupyter-run-repl jupyter-server-list-kernels))

                             (my/setup-package-with-hooks org-protocol
                                                          :demand t
                                                          :config
                                                          (add-to-list 'org-capture-templates
                                                                       '("j" "Protocol" entry (file "")
                                                                         "* TODO %?[[%:link][%:description]] %U\n%i\n" :prepend t))
                                                          (add-to-list 'org-capture-templates
                                                                       '("L" "Protocol Link" entry (file "")
                                                                         "* TODO %?[[%:link][%:description]] %U\n" :prepend t)))

                             (my/setup-package-with-hooks org-download
                                                          :after org
                                                          :custom (org-download-screenshot-method "xclip -selection clipboard -t image/png -o > '%s'")
                                                          :config
                                                          (add-hook 'dired-mode-hook #'org-download-enable)
                                                          :bind (:map org-mode-map
                                                                      (("s-Y" . org-download-screenshot)
                                                                       ("s-y" . org-download-yank))))

                             (my/setup-package-with-hooks org-attach-screenshot
                                                          :bind ("<f6> s" . org-attach-screenshot)
                                                          :config
                                                          (setq org-attach-screenshot-dirfunction
                                                                (lambda ()
                                                                  (progn (cl-assert (buffer-file-name))
                                                                         (concat (file-name-sans-extension (buffer-file-name))
                                                                                 "-att")))
                                                                org-attach-screenshot-command-line "gnome-screenshot -a -f %f"))

                             (my/setup-package-with-hooks xclip
                                                          :config
                                                          (setq xclip-program "wl-copy")
                                                          (setq xclip-select-enable-clipboard t)
                                                          (setq xclip-mode t)
                                                          (setq xclip-method 'wl-copy))

                             (my/setup-package-with-hooks magit
                                                          :config
                                                          (transient-append-suffix 'magit-push "-F"
                                                            '(1 "-m" "Create Merge Request" "--push-option=merge_request.create"))
                                                          (global-set-key (kbd "C-x g") 'magit-status)
                                                          (magit-auto-revert-mode))

                             (my/setup-package-with-hooks vertico-directory
                                                          :after vertico
                                                          :ensure nil
                                                          :bind (:map vertico-map
                                                                      ("RET" . vertico-directory-enter)
                                                                      ("DEL" . vertico-directory-delete-char)
                                                                      ("M-DEL" . vertico-directory-delete-word))
                                                          :hook (rfn-eshadow-update-overlay . vertico-directory-tidy))

                             (my/setup-package-with-hooks orderless
                                                          :custom
                                                          (completion-styles '(orderless basic))
                                                          (completion-category-defaults nil)
                                                          (completion-category-overrides '((file (styles partial-completion)))))

                             (my/setup-package-with-hooks align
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
                                                                         (modes quote (haskell-mode literate-haskell-mode)))))

                             (my/setup-package-with-hooks embark
                                                          :config
                                                          (keymap-set vertico-map "M-e" 'embark-export)
                                                          (use-package embark-consult))

                             (my/setup-package-with-hooks avy
                                                          :bind (("M-g d" . avy-goto-char-timer)
                                                                 ("M-g l" . avy-goto-line)))

                             (my/setup-package-with-hooks reformatter
                                                          :config
                                                          (reformatter-define deno-format-html
                                                            :program "deno"
                                                            :args '("fmt" "--ext" "html" "-"))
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
                                                                   local-minor-modes))))

                             (my/setup-package-with-hooks whitespace
                                                          :diminish whitespace-mode
                                                          :custom (whitespace-style '(face trailing tabs empty space-after-tab space-before-tab tab-mark))
                                                          :config
                                                          (add-hook 'prog-mode-hook 'whitespace-mode))

                             (my/setup-package-with-hooks shr
                                                          :defer t
                                                          :config
                                                          (setq shr-width 120)
                                                          (setq shr-external-browser 'eww-browse-url)
                                                          (setq shr-color-visible-luminance-min 80))

                             (my/setup-package-with-hooks terraform-mode
                                                          :ensure t
                                                          :defer t)

                             (my/setup-package-with-hooks outline-indent
                                                          :ensure t
                                                          :defer t
                                                          :commands outline-indent-minor-mode
                                                          :hook ((yaml-mode . outline-indent-minor-mode)
                                                                 (yaml-ts-mode . outline-indent-minor-mode)
                                                                 (python-mode . outline-indent-minor-mode)
                                                                 (python-ts-mode . outline-indent-minor-mode))
                                                          :custom (outline-indent-ellipsis " \u25bc "))

                             (my/setup-package-with-hooks nix-haskell-mode
                                                          :hook (haskell-mode . nix-haskell-mode))

                             (my/setup-package-with-hooks go-mode
                                                          :config
                                                          (add-hook 'before-save-hook #'gofmt-before-save))

                             (my/setup-package-with-hooks python
                                                          :after pylint
                                                          :ensure t
                                                          :mode ("\\.py\\'" . python-mode)
                                                          :config
                                                          (add-hook 'python-mode-hook 'format-all-mode)
                                                          (setq python-shell-interpreter "python3"))

                             (my/setup-package-with-hooks micromamba
                                                          :ensure nil)

                             (my/setup-package-with-hooks lsp-metals
                                                          :ensure t
                                                          :custom (lsp-metals-enable-semantic-highlighting t)
                                                          :hook (scala-mode . lsp))

                             (provide 'list-packages)
