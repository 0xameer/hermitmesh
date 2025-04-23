;; (defadvice terminal-init-screen
;;   ;; The advice is named `tmux', and is run before `terminal-init-screen' runs.
;;   (before tmux activate)
;;   ;; Docstring. This describes the advice and is made available inside emacs;
;;   ;; for example when doing C-h f terminal-init-screen RET
;;   "Apply xterm keymap, allowing use of keys passed through tmux."
;;   ;; This is the elisp code that is run before `terminal-init-screen'.
;;   (if (getenv "TMUX")
;;     (let ((map (copy-keymap xterm-function-map)))
;;     (set-keymap-parent map (keymap-parent input-decode-map))
;; (set-keymap-parent input-decode-map map))))
(add-hook 'term-setup-hook
  '(lambda ()
     (define-key function-key-map "\e[1;3A" [M-up])
     (define-key function-key-map "\e[1;3B" [M-down])
     (define-key function-key-map "\e[1;3C" [M-right])
     (define-key function-key-map "\e[1;3D" [M-left])))
(use-package emamux
  :ensure t)
(defun my/tmux-sessions ()
  "List all Tmux sessions"
  (interactive)
  (let* ((choices (emamux:get-sessions)))
(completing-read "Sessions: " choices)))

(defun my/tmux-windows ()
  "List all windows inside of a specific Tmux session"
  (interactive)
  (let* ((emamux:session "51")
 (choices (emamux:list-windows)))
(completing-read "Window: " choices)))

(defun my/tmux-rename-window ()
  "Rename window"
  (interactive)
  (let* ((emamux:session "2")
 (window (emamux:get-window))
 (name (read-string "Name: ")))
(emamux:tmux-run-command t "rename-window" name)))

(defun my/tmux-rename-session ()
  "Rename session"
  (interactive)
  (let* ((emamux:session "2")
 (name (read-string "Name: ")))
(emamux:tmux-run-command t "rename-session" "-t" emamux:session name)))

(defun my/hide-status-bar ()
  "Hide status bar"
  (interactive)
  (let* ((emamux:session "9"))
(emamux:tmux-run-command t "set" "-t" emamux:session "status" "off")))
(provide 'my-tmux)
