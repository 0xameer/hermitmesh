;;; -*- lexical-binding: t -*-
(define-derived-mode emacs-lisp-macroexpand-mode emacs-lisp-mode
  "Macro Expansion"
  "Major mode for displaying Emacs Lisp macro expansions."
  (setf buffer-read-only t))

(define-key emacs-lisp-mode-map
            (kbd "C-c m") 'macroexpand-point)

(defun macroexpand-point (arg)
  "Apply `macroexpand' to the S-expression at point and show
the result in a temporary buffer. If already in such a buffer,
expand the expression in place.

With a prefix argument, perform `macroexpand-all' instead."
  (interactive "P")
  (let ((bufname "*emacs-lisp-macroexpansion*")
        (bounds (bounds-of-thing-at-point 'sexp))
        (expand (if arg #'macroexpand-all #'macroexpand)))
    (unless bounds
      (error "No S-expression at point."))
    (let* ((beg (car bounds))
           (end (cdr bounds))
           (expansion
            (funcall expand
                     (first
                      (read-from-string
                       (buffer-substring beg end))))))
      (if (eq major-mode 'emacs-lisp-macroexpand-mode)
          (let ((inhibit-read-only t)
                (full-sexp
                 (car (read-from-string
                       (concat
                        (buffer-substring (point-min) beg)
                        (prin1-to-string expansion)
                        (buffer-substring end (point-max)))))))
            (delete-region (point-min) (point-max))
            (save-excursion
              (pp full-sexp (current-buffer)))
            (goto-char beg))
        (let ((temp-buffer-show-hook '(emacs-lisp-macroexpand-mode)))
          (with-output-to-temp-buffer bufname
            (pp expansion)))))))
(provide 'macro-expander)
