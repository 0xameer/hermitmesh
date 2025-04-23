(provide 'my-notmuch)

(use-package notmuch
  :commands notmuch-hello
  :bind (("C-c m" . notmuch-hello))
  :config
  (progn
    (unless (or (file-exists-p "~/Mail/store/.notmuch")
                (file-exists-p "~/Maildir/.notmuch"))
      (setq notmuch-command "notmuch-spigot"))
    (setq notmuch-search-oldest-first t
          notmuch-hello-hide-tags '(".bf_spam" ".bf_ham")
          notmuch-hello-thousands-separator "."
          notmuch-saved-search-sort-function 'notmuch-sort-saved-searches
          notmuch-archive-tags '("-inbox" "-unread"))
    (setq notmuch-search-line-faces
          '(("unread" . notmuch-search-unread-face)
            ("flagged" . notmuch-search-flagged-face)
            ("pagerduty" :foreground "green" :background "red")
            ("concur" :foreground "green" :background "red")
            ("alerts" :background "grey30")
            ("cron" :background "grey30")
            ("review" :background "#2B2900")
            ("ticket" :background "#260026")
            ("dogfood" :background "#012000")
            ("lists/transtaskforce" :background "#090033")
            )))
  (defun notmuch-search-apply-tag-macro (key)
    (interactive "k")
    (let ((macro (assoc key notmuch-tag-macro-alist)))
      (notmuch-search-tag (cdr macro))))

  (defun notmuch-show-apply-tag-macro (key)
    (interactive "k")
    (let ((macro (assoc key notmuch-tag-macro-alist)))
      (notmuch-show-tag (cdr macro))))
  (define-key notmuch-search-mode-map "`" 'notmuch-search-apply-tag-macro)
  (define-key notmuch-show-mode-map "`" 'notmuch-show-apply-tag-macro))

;; smtpmail is packages with emacs only
(async-start
 `(lambda ()
    (require 'smtpmail)
    (with-temp-buffer
      (insert ,(buffer-substring-no-properties (point-min) (point-max)))
      ;; Pass in the variable environment for smtpmail
      ,(async-inject-variables "\\`\\(smtpmail\\|\\(user-\\)?mail\\)-")
      (smtpmail-send-it)))
 'ignore)
;; (use-package sendmail
;;   :requires
;;   (conf-crypt)
;;   :when
;;   (conf:executables-p (list "msmtp"))
;;   :custom
;;   ;; Use `sendmail' interface with `msmtp' backend.
;;   (send-mail-function 'sendmail-send-it)
;;   (sendmail-program "msmtp")
;;   ;; Use sender address from the `From' clause of the header.
;;   (mail-specify-envelope-from t)
;;   (message-sendmail-envelope-from 'header)
;;   (mail-envelope-from 'header)
;;   ;; Do not append Message-Id. I will be added by the mail server.
;;   (message-required-mail-headers '(From Subject Date))
;;   :config
;;   ;; `dummy' is not a real password entry. It exists solely for this advices.
;;   (define-advice message-send-mail-with-sendmail (:before ())
;;     (password-store-get "dummy")))
