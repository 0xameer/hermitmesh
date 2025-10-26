;;; my-macros.el --- Macros for repetitive init.el patterns  -*- lexical-binding: t -*-

;; Macro for adding a single hook to a function
(defmacro my/add-hook (hook func)
  `(add-hook ,hook ,func))

;; Macro for simple use-package declaration with :ensure and optional keywords
(defmacro my/use-package-basic (package &rest body)
  `(use-package ,package
     :ensure t
     ,@body))

;; Macro for use-package with a :hook keyword supporting multiple mode hooks

(defmacro my/use-package-hook (package hook-list &rest body)
  "Use-package with hooks and optional body."
  (declare (indent 1))
  `(use-package ,package
     :ensure t
     :hook ,hook-list
     ,@body))
;; Macro for setting multiple variables with setq or setq-default concisely

(defmacro my/setq-multiple (setq-fn &rest pairs)
  "Set multiple variables concisely with SETQ-FN (setq or setq-default)."
  (declare (debug (&rest (symbolp form))))
  `(,setq-fn
    ,@(apply #'append (mapcar (lambda (pair) (list (car pair) (cdr pair))) pairs))))
;; Macro to define a simple minor mode with doc, lighter and keymap
(defmacro my/define-minor-mode (name doc lighter keymap &rest body)
  `(define-minor-mode ,name
     ,doc
     :init-value nil
     :lighter ,lighter
     :keymap ,keymap
     ,@body))

(defmacro my/do-block (&rest body)
  "Evaluate BODY forms in sequence, like progn."
  `(progn ,@body))


;; Macro for defining multiple global key bindings
(defmacro my/global-set-keys (&rest key-fn-pairs)
  `(progn
     ,@(mapcar (lambda (pair)
                 `(global-set-key (kbd ,(car pair)) ,(cdr pair)))
               key-fn-pairs)))

;; --- Domain-specific macro example for package declaration ---
(defmacro my/setup-package-with-hooks (package &rest args)
  "Declare a use-package for PACKAGE with keyword args ARGS.
Supports :ensure, :after, :hook, :init, :config, :bind, :demand, :commands, etc."
  (let* ((extract-keys '(:hook :after :init :config :bind :demand :commands :ensure
                               :custom :ensure-system-package :defer :load-path
                               :mode :interpreter :preface :disabled))
         (ordered-args
          (cl-loop for key in extract-keys
                   append (let ((val (plist-get args key)))
                            (when val (list key val)))))
         (other-args
          (cl-loop for (key val) on args by #'cddr
                   unless (memq key extract-keys)
                   append (list key val))))
    `(apply #'use-package ',package
            (append (list ,@other-args ,@ordered-args)))))

(defmacro my/use-package-magit-forge-command (name &rest body)
  "A macro to declare magit and forge related commands with common boilerplate."
  `(use-package ,name
     :ensure t
     :after (magit forge)
     ,@body))

(defmacro my/use-package-w3m-utils (name &rest body)
  "Declare w3m utility commands with deferred loading."
  `(use-package ,name
     :ensure t
     :after w3m
     :commands (w3m-skip-in-google
                w3m-skip-in-stackoverflow
                w3m-hide-stuff)
     ,@body))
;;  body contains proper keyword-value pairs or forms that make the overall use-package form valid most often :config, :hook, :bind, etc.

(defmacro my/use-package-haskell-ghc-utils (name &rest body)
  "Define Haskell GHC project utilities with shared setup."
  `(use-package ,name
     :after (haskell-mode magit forge eglot)
     :commands
     (rgrep-ghc compile-ghc open-issue-at-point open-MR-at-point open-GHC-style-note-at-point open-GHC-style-note)
     ,@body))

;;; Commands with common deps and behavior

(defmacro my/use-package-project-command (name &rest body)
  "Custom use-package macro for project commands to reduce boilerplate."
  `(use-package ,name
     :ensure t
     :after project
     ,@body))

;; for themes etc IGNORE with use package configs including :config, :hook, or :bind clause

(defmacro my/install-packages (packages)
  "Install basic PACKAGES with use-package and :ensure t."
  `(progn
     ,@(mapcar (lambda (pkg)
                 `(use-package ,pkg :ensure t))
               packages)))


(provide 'my-macros)
;;; my-macros.el ends here
