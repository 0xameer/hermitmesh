1;; Enable various Common Lisp features.
(require 'cl-lib)

(defvar init.el-errors '()
  "A list of errors that occured during initialization. Each
error is of the form (MARKER . MESSAGE).")

(defvar init.el-missing-packages '()
  "The list of packages that init.el tried to install, but
  couldn't, e.g., because there is no internet connection.")

(defvar init.el-missing-features '()
  "A list of features that were demanded during initialization,
  but could not be required.")

(defvar init.el-marker (make-marker)
  "Approximation to the currently executed position in
  init.el. Used to generate accurate error messages.")

(defun init.el-display-summary ()
  (if (not init.el-errors)
      (message "Initialization successful - happy hacking.")
    (message
     "There have been %d error(s) and %d missing package(s) during init:\n%s"
     (length init.el-errors)
     (length init.el-missing-packages)
     (mapconcat
      (lambda (init.el-error)
        (pcase-let ((`(,marker . ,msg) init.el-error))
          (format "Line %d: %s"
                  (save-excursion
                    (set-buffer (marker-buffer marker))
                    (line-number-at-pos (marker-position marker)))
                  msg)))
      init.el-errors
      "\n"))))

(defmacro init.el-with-error-handling (&rest body)
  "Useful during Emacs initialization. Catch and all errors and
add them to `init.el-errors'."
  (let ((err (make-symbol "err")))
    `(condition-case-unless-debug ,err
         ,(macroexp-progn body)
       (error
        (push
         (cons (copy-marker init.el-marker)
               (error-message-string ,err))
         init.el-errors)))))

(defun init.el-execute-next-src-block ()
  "Execute the next emacs-lisp source code block. Return T if a
block was successfully executed and NIL if no block could be
found."
  (let ((block-executed-p nil)
        (buffer (current-buffer))
        (src-regexp ;; copy paste from org mode's ob-core.el
         (concat
          ;; (1) indentation                 (2) lang
          "^\\([ \t]*\\)#\\+begin_src[ \t]+\\([^ \f\t\n\r\v]+\\)[ \t]*"
          ;; (3) switches
          "\\([^\":\n]*\"[^\"\n*]*\"[^\":\n]*\\|[^\":\n]*\\)"
          ;; (4) header arguments
          "\\([^\n]*\\)\n"
          ;; (5) body
          "\\([^\000]*?\n\\)??[ \t]*#\\+end_src")))
    ;; scan for org babel source code blocks
    (while (and (not block-executed-p)
                (re-search-forward src-regexp nil t))
      (let ((lang (match-string-no-properties 2))
            (switches (match-string-no-properties 3))
            (header-args (match-string-no-properties 4))
            (beg-body (match-beginning 5))
            (end-body (match-end 5))
            (end-block (match-end 0)))
        (when (and (string-equal lang "emacs-lisp")
                   ;; TODO relax the heuristics when to execute a src-block
                   (string-equal header-args "")
                   (string-equal switches ""))
          ;; a suitable source code block is found, execute it cautiously
          (goto-char beg-body)
          (save-restriction
            (narrow-to-region beg-body end-body)
            ;; execute each s-expression individually
            (while (scan-sexps (point) 1)
              (save-window-excursion
                (eval
                 (prog1 (read buffer)
                   (set-marker init.el-marker
                               (scan-sexps (point) -1)
                               buffer)))))
            (setf block-executed-p t)))
        (goto-char end-block)))
    block-executed-p))

(defun init ()
  "Traverse the initialization file and try to execute all its source
blocks. Any errors that occur are stored in `init.el-errors'."
  (interactive)
  (setq init.el-errors '())
  (setq init.el-missing-packages '())
  (setq init.el-missing-features '())

  ;; now execute all relevant org-src blocks
  (let ((inhibit-redisplay (not init-file-debug)) ;; less flickering
        (message-log-max init-file-debug)         ;; silence
        (inhibit-message (not init-file-debug)))  ;; more silence in Emacs 25+
    (save-window-excursion
      (find-file-existing user-init-file)
      (emacs-lisp-mode) ;; make forward-sexp etc. behave well
      (while (init.el-with-error-handling
              (init.el-execute-next-src-block)))
      (unless init-file-debug
        (kill-buffer "*Messages*")) ;; clear *Messages*
      (goto-char (point-min))
      (revert-buffer nil 1)
      (org-mode)))
  (when (interactive-p)
    (init.el-display-summary)))

(init)

;; Make `load' skip the rest of this file.  Then restore the previous
;; behavior of LOAD.
(setf load-read-function
      (lambda (&optional stream)
        (set-buffer stream)
        (goto-char (point-max))
        '(setf load-read-function nil)))
;; Define error signals for missing packages and features.
(cl-flet ((define-error (name message)
            (if (fboundp 'define-error)
                (define-error name message)
              (put name
                   'error-conditions
                   `(error ,name))
              (put name 'error-message message))))
  (define-error 'package-error "Missing package(s)")
  (define-error 'feature-error "Missing feature(s)"))

(defun ensure-package (package)
  "Ensure that the designated PACKAGE is installed."
  (straight-use-package package)
  (ignore-errors (require package)))

(defun ensure-packages (&rest packages)
  "Ensure that the designated PACKAGES are installed."
  (mapc 'ensure-package packages))

(defun ensure-file (filename)
  "Ensure that FILENAME points to an existing file.  Create
directories and the file if necessary."
  (make-directory (file-name-directory filename) t)
  (unless (file-exists-p filename)
    (write-region "" nil filename)))

(defun ensure-files (&rest filenames)
  "Ensure that the supplied FILENAMES point to existing files.  Create
directories and files if necessary."
  (mapc 'ensure-file filenames))
;; epilogue
(defvar init.el-epilogue-hook '()
  "Hook run after processing all Emacs initialization.")

(add-hook
 'window-setup-hook
 (lambda ()
   (run-at-time
    0.02 nil
    (lambda ()
      (run-hooks 'init.el-epilogue-hook)))))

(defmacro init.el-epilogue (&rest body)
  "Have the expressions in BODY evaluated briefly after all Emacs
initialization has finished."
  (when body
    `(add-hook 'init.el-epilogue-hook
               (lambda () ,@body)
               t)))
(init.el-epilogue
 (init.el-display-summary))
(provide 'my-boot)
