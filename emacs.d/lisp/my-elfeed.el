;;(clrhash elfeed-search-cache)
;; Load elfeed-org
(require 'elfeed-org)

;; Initialize elfeed-org
;; This hooks up elfeed-org to read the configuration when elfeed
;; is started with =M-x elfeed=
(elfeed-org)

;; Optionally specify a number of files containing elfeed
;; configuration. If not set then the location below is used.
;; Note: The customize interface is also supported.
(setq rmh-elfeed-org-files (list "~/.emacs.d/elfeed.org"))
(defun elfeed-search-format-date (date)
  (format-time-string "%Y-%m-%d %H:%M" (seconds-to-time date)))
(custom-set-faces
 '(elfeed-search-date-face
   ((t :foreground "#f0f"
       :weight extra-bold
       :underline t))))
;; (let ((feed (elfeed-db-get-feed "https://nullprogram.com/feed/")))
;;   (setf (elfeed-feed-title feed) "Seriously Handsome Programmer"))
;; (defadvice elfeed-search-update (before nullprogram activate)
;;   (let ((feed (elfeed-db-get-feed "https://nullprogram.com/feed/")))
;;     (setf (elfeed-feed-title feed) "Seriously Handsome Programmer")))
(add-hook 'elfeed-new-entry-hook
          (elfeed-make-tagger :feed-url "youtube\\.com"
                              :add '(video youtube)))
(add-hook 'elfeed-new-entry-hook
          (elfeed-make-tagger :before "2 weeks ago"
                              :remove 'unread))
(add-hook 'elfeed-new-entry-hook
          (elfeed-make-tagger :feed-url "example\\.com"
                              :entry-title '(not "something interesting")
                              :add 'junk
                              :remove 'unread))
;; (setq elfeed-feeds
;;       '(("https://nullprogram.com/feed/" blog emacs)
;;         "http://www.50ply.com/atom.xml"  ; no autotagging
;;         ("http://nedroid.com/feed/" webcomic)))

(defun hundred-times-better (entry)
  (let* ((original (elfeed-deref (elfeed-entry-content entry)))
         (replace (replace-regexp-in-string "keyboard" "leopard" original)))
    (setf (elfeed-entry-content entry) (elfeed-ref replace))))
(add-hook 'elfeed-new-entry-hook #'hundred-times-better)
(setf ref (elfeed-ref "Hello, World"))
(elfeed-deref ref)
(with-elfeed-db-visit (entry _)
  (setf (elfeed-entry-content entry) nil))
(add-hook 'elfeed-new-entry-hook
          (lambda (entry) (setf (elfeed-entry-content entry) nil)))
(provide 'my-elfeed)
