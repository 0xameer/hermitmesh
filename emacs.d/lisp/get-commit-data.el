(require 'parse-commit-data)
(require 'url)

(defvar github-committers nil
  "A list of recent committers to a Github repository.")

(defun github-committer (commit-obj)
  (format "%s <%s>"
          (query-tree commit-obj 'commit 'author 'name)
          (query-tree commit-obj 'commit 'author 'email)))

(defun parse-github-commits (events)
  (goto-char url-http-end-of-headers)
  (setq github-committers
        (seq-map #'github-committer (json-read))))

(url-retrieve
 "https://api.github.com/repos/emacs-lsp/lsp-mode/commits?per_page=5"
 'parse-github-commits)

(provide 'parse-commit-data)
