(use-package deferred :defer t :ensure t)
(require 'dash)

(defface my/article-aid-face  '((t (:weight bold :height 1.1 :box (:line-width 2 :color "grey75" :style released-button))))
  "Article aid face")

(defvar my/article-aid-face 'my/article-aid-face
  "Article aid var")


(defvar my/prev-summarizing-request nil
  "The previous request made, this is to prevent extra request being made.
    This can be made into a function is so desired")

(defun my/gnus-article-summary ()
  "Show a summary for each article I visit"
  (when my/prev-summarizing-request
    (deferred:cancel my/prev-summarizing-request))

  (lexical-let* ((current-message (my/article-body))
                 (summary (my/summarize-text current-message)))
    (setq my/prev-summarizing-request summary)

    (deferred:$
      summary
      (deferred:nextc it
        (lambda (summarizies)
          (with-current-buffer gnus-summary-buffer
            (let ((summarizies summarizies))
              (setq gnus-article-emphasis-alist
                    (-concat
                     (mapcar (lambda (summary-text)
                               (list
                                (regexp-quote summary-text)
                                0
                                0
                                'my/article-aid-face))
                             summarizies)
                     gnus-article-emphasis-alist))))
          (with-current-buffer gnus-article-buffer
            (message "Emphasizing article aids")
            (article-emphasize))
          (with-current-buffer gnus-summary-buffer
            (setq gnus-article-emphasis-alist
                  (-filter (lambda (emphasis)
                             (not (eq (nth 3 emphasis) my/article-aid-face )))
                           gnus-article-emphasis-alist)))))
      (deferred:nextc it
        (lambda ()
          (setq my/prev-summarizing-request nil))))))

(add-hook 'gnus-article-prepare-hook #'my/gnus-article-summary)
(provide 'mygnus)
