(use-package htmlize
  :commands (htmlize-buffer
             htmlize-file
             htmlize-many-files
             htmlize-many-files-dired
             htmlize-region))

(use-package notmuch
  :if (executable-find "notmuch")

  :bind (:map notmuch-search-mode-map
              ("K" . (lambda ()
                       "mark message as killed"
                       (interactive)
                       (notmuch-search-tag (list "+killed" "-inbox")))))
  ;; :setq ((mail-user-agent . 'notmuch-user-agent)
  ;;        (mm-text-html-renderer . 'w3m-standalone)
  ;;        ;;(notmuch-multipart/alternative-discouraged . ("text/html" "text"))
  ;;        (notmuch-multipart/alternative-discouraged . '("text/plain" "text/html"))
  ;;        (notmuch-show-logo . nil)
  ;;        ;;(notmuch-always-prompt-for-sender . t)
  ;;        (notmuch-archive-tags . '("-inbox" "-unread"))
  ;;        (notmuch-crypto-process-mime . t)
  ;;        ;;(notmuch-labeler-hide-known-labels . nil)
  ;;        (notmuch-search-oldest-first . nil)
  ;;        (notmuch-draft-save-plaintext . t))
  :config
  (defun conf:notmuch-mark-read-and-delete ()
    (interactive)
    (notmuch-search-tag '("-unread" "+delete"))
    (notmuch-search-archive-thread))

  (defun conf:notmuch-update ()
    (interactive)
    ;; create output buffer and jump to beginning
    (let ((buf (get-buffer-create "*notmuch update*")))
      (with-current-buffer buf
        (erase-buffer))
      (set-process-sentinel
       (start-process-shell-command "notmuch update" buf "offlineimap -u basic && notmuch new && afew -a -t")
       ;; refresh notmuch buffers if sync was successful
       (lambda (_process event)
         (if (string= event "finished\n")
             (notmuch-refresh-all-buffers))))))
  (run-with-timer 0 60 'conf:notmuch-update))



;; (use-package org-notmuch
;;   :after (:any org notmuch))
(use-package ol-notmuch
  :ensure t
  :bind
  ("C-c l" . org-store-link))

;; (use-package org-msg
;; :config
;;   ;;(org-msg-mode)
;;   )


;; First, install notmuch-bookmarks:
(use-package notmuch-bookmarks

  :after notmuch
  :config (notmuch-bookmarks-mode))

;; Second, install the alert package:

(use-package org-caldav
  :config
  (setq org-caldav-url "https://cloud.disroot.org/remote.php/dav/calendars")
  (setq org-caldav-calendar-id "work")
  (setq org-caldav-inbox "/home/xameer/org/work/calendar.org")
  (setq org-icalendar-timezone "Asia/Kolkata")
  )


(use-package calfw-org
  ;; :after
  ;; (org-gcal)
  :ensure t
  :bind
  ("C-c k" . conf:open-calendar)
  :config
  (defun conf:open-calendar ()
    "Custom `calfw' calendar."
    (interactive)
    (require 'calfw)
    (cfw:open-calendar-buffer
     :contents-sources (list (cfw:org-create-source "Green"))))

  (setq cfw:org-capture-template
        '( "f"  "calfw2org" entry
           (file "~/org/schedule.org" )
           "* %?\n %(cfw:org-capture-day)" ))
  (add-to-list 'org-capture-templates cfw:org-capture-template))
(use-package calfw
  :defer 1
  :bind ((:map cfw:calendar-mode-map
               ;;("C-<f1>" . show-cfw-help)
               ("r" . cfw-refresh)
               ))
  :init
  (require 'calfw-org)
  (require 'calfw-ical)
  (setq cfw:org-overwrite-default-keybinding t)
  ;;(toggle-frame-maximized)
  ;;(set-frame-parameter nil 'fullscreen 'maximized)

  :config
  ;; Month
  (setq calendar-month-name-array
        ["January" "February" "March"     "April"   "May"      "June"
         "July"    "August"   "September" "October" "November" "December"])
  ;; Week days
  (setq calendar-day-name-array
        ["Sunday" "Monday" "Tuesday" "Wednesday" "Thursday" "Friday" "Saturday"])
  ;; First day of the week
  (setq calendar-week-start-day 1) ; 0:Sunday, 1:Monday


  ;; Default setting
  (setq cfw:fchar-junction ?+
        cfw:fchar-vertical-line ?|
        cfw:fchar-horizontal-line ?-
        cfw:fchar-left-junction ?+
        cfw:fchar-right-junction ?+
        cfw:fchar-top-junction ?+
        cfw:fchar-top-left-corner ?+
        cfw:fchar-top-right-corner ?+ )
  )

(defun my-window-displaying-agenda-p (window)
  (equal (with-current-buffer (window-buffer window) major-mode)
         'org-agenda-mode))

(defun my-position-calendar-buffer (buffer alist)
  (let ((agenda-window (car (remove-if-not #'my-window-displaying-agenda-p (window-list)))))
    (when agenda-window
      (if (not (get-buffer-window "*Calendar*"))
          (let ((desired-window (split-window agenda-window nil 'below)))
            (set-window-buffer desired-window buffer)
            desired-window)))))

(add-to-list 'display-buffer-alist (cons "\\*Calendar\\*" (cons #'my-position-calendar-buffer nil)))

(defun side-by-side-agenda-view ()

  (progn

    (org-agenda nil "a")

    (split-window-right)

    (org-agenda-redo)

    (split-window-below)

    (other-window 1)

    (cfw:open-org-calendar)

    ;;(setq org-agenda-sticky t)

    (other-window 1)

    (org-agenda nil "p")

    ;;(setq org-agenda-sticky nil)
    ))



(defun show-my-agenda ()

  (interactive)

  (let ((tab-bar-index (tab-bar--tab-index-by-name "Agenda")))

    (if tab-bar-index

        (tab-bar-select-tab (+ tab-bar-index 1))

      (progn

        (tab-bar-new-tab)

        (tab-bar-rename-tab "Agenda")

        (side-by-side-agenda-view)

        (message "Agenda loaded")))))

(provide 'web-services)
