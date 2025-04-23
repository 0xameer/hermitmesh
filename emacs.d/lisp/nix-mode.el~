(use-package nix-mode
  :ensure t
  :mode (("\\.nix\\'" . nix-mode)
         ("\\.drv\\'" . nix-drv-mode))
  ;;:init
  ;;(setq nix-nixfmt-bin "nixfmt")
  ;;:config
  ;;(my/add-hooks '(nix-mode-hook) (subword-mode 1))
  ;;(my/define-major-mode-key 'nix-mode "s" 'my/nix-format-and-save)
  ;;(my/define-major-mode-key 'nix-mode "m" 'my/nix-mark-multiline-string)
  ;;(define-key nix-mode-map (kbd "C-c '") 'my/nix-edit-indirect-multiline-string)
  )

(defun my/nix-format-and-save ()
  (interactive)
  (nix-format-buffer)
  (save-buffer))

(defun my/nix-mark-multiline-string ()
  (interactive)
  (deactivate-mark)
  (re-search-backward "''$" nil t)
  (next-line)
  (beginning-of-line 1)
  (call-interactively 'set-mark-command)
  (re-search-forward "^\s*''" nil t)
  (previous-line)
  (end-of-line 1))

(defun my/nix-edit-indirect-multiline-string ()
  (interactive)
  (my/nix-mark-multiline-string)
  (my/edit-indirect-region))

(use-package nix-drv-mode
  :ensure nix-mode
  :mode "\\.drv\\'")
(use-package nix-shell
  :ensure nix-mode
  :commands (nix-shell-unpack nix-shell-configure nix-shell-build))
(use-package nix-repl
  :ensure nix-mode
  :commands (nix-repl))
(provide 'my-nix-mode)
