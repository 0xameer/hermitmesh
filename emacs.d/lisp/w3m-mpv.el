(defvar video-args (list "--loop" "--no-video-title"))

(apply #'start-process
   (append
    (list "w3m-mpv" nil "mpv")
    video-args
    (list url)))

(defun my/start-process (process-name command command-args)
  (apply #'start-process
     (list process-name nil command)
     command-args))
(defun my/w3m-single-page-process (result)
  "If the page process is a singleton, adjust page container accordingly."
  (when result
    (lexical-let ((this-page (current-buffer))
        (active-process nil))
      (mapc
       (lambda (page)
         (with-current-buffer page
           (when (process-live-p my/w3m-page-process)
             (setq active-process my/w3m-page-process))

           (setq-local my/w3m-page-process nil)))
       (w3m-list-buffers))
      (with-current-buffer this-page
        (setq-local my/w3m-page-process active-process))))
  result)

(advice-add 'my/w3m-view-video :filter-return  #'my/w3m-single-page-process)
(defun my/w3m-video-url-p (url)
  "Check if URL is a video."
  (ignore-errors
    (lexical-let* ((pieces (w3m-parse-http-url url))
        (host (elt pieces 1))
        (path (elt pieces 3)))
      (if (or (and (string= host "www.youtube.com")
                (string-prefix-p "/watch" path)))
          url nil))))
(defun my/w3m-view-this-video-external (url)
  "View this video externally"
  (lexical-let ((video-url (my/w3m-video-url-p (my/w3m-video))))
    (when
        (and video-url
           (yes-or-no-p
            (format "%s is a video, view it with %s?"
                    video-url my/w3m-video-executable)))
      (my/w3m-view-video))))

(add-hook 'w3m-display-hook #'my/w3m-auto-kill-page-process t)
(add-hook 'w3m-display-hook #'my/w3m-view-this-video-external t)
(provide 'w3m-mpv)
