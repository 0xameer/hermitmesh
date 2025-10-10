(require 'url)

(defun parse-github-commits (events)
  (goto-char url-http-end-of-headers)
  (setq github-committers
        (thread-last
          (json-read)
          (seq-map (lambda (obj)
                     (let* ((commit (gethash "commit" obj))
                            (author (gethash "author" commit))
                            (name   (gethash "name"   author))
                            (email  (gethash "email"  author)))
                       (format "%s <%s>" name email))
                     )))))

(url-retrieve "https://api.github.com/repos/stedolan/jq/commits?per_page=5" 'parse-github-commits)

(format "%s <%s>"
        (query-tree obj 'commit 'committer 'name)
        (query-tree obj 'commit 'committer 'email))

(defun query-tree (data-structure &rest query)
  "Return value from DATA-STRUCTURE based on elements of QUERY."
  (query-tree-parse query data-structure))

(defun query-tree-parse (query tree)
  "Return value of QUERY from TREE data structure."
  (if (null query)
      tree
    (query-tree-parse (cdr query)
                      (query-tree--parse-node (car query) tree))))
(defun query-tree--parse-node (node tree)

  (cond
   ((null tree)                        nil)
   ((hash-table-p tree)                 (or (gethash node tree)
                                            (gethash (symbol-name node) tree)))
   ((and (numberp node)  (seqp tree))       (seq-elt tree node))
   ((and (eq node :first) (seqp tree))      (car node))
   ((and (eq node :last) (seqp tree))       (last node))

   ((assoc node tree)                       (alist-get node tree))
   ((plistp tree)                           (plist-get tree node))
   (t                                  (error "query-tree: Looking for '%s' in %s" node tree))))

(let ((json-object-type 'plist)
      (json-key-type    'symbol)
      (json-array-type  'list))
  (let ((data (json-read)))
    ;; ...

    ((and (listp node)   (cl-struct-p tree)) (cl-struct-slot-value (car tree) (cadr tree) node))

    ;; unit test

    (ert-deftest query-tree-walk-tree-test ()
      ;; PLIST:
      (let ((data '(:a 1 :b 2 :c 3)))
        (should (eq (query-tree--parse-node :b data) 2)))
      ;; ALIST:
      (let ((data '((pine . cones) (oak . acorns) (maple . seeds))))
        (should (eq (query-tree--parse-node 'oak data) 'acorns)))
      ;; LIST, aka a sequence
      (let ((data '(a b c d e f)))
        (should (eq (query-tree--parse-node 3 data) 'd)))
      ;; VECTOR:
      (let ((data [a b c d e]))
        (should (eq (query-tree--parse-node 2 data) 'c)))
      ;; HASH TABLE with strings:
      (let ((h (make-hash-table :test 'equal)))
        (puthash "a" 1 h)
        (puthash "b" 2 h)
        (puthash "c" 3 h)
        (should (eq (query-tree--parse-node "b" h) 2))
        (should (eq (query-tree--parse-node 'b h) 2)))
      ;; HASH TABLE with symbols:
      (let ((h (make-hash-table)))
        (puthash 'a 1 h)
        (puthash 'b 2 h)
        (puthash 'c 3 h)
        (should (eq (query-tree--parse-node 'b h) 2))))
    ;; verification of f
    (ert-deftest query-tree-parse-tree-test ()
      (should (null (query-tree-parse nil nil)))
      (let ((data :final))
        (should (eq (query-tree-parse nil data) :final)))
      (let ((data [ a b c d e f ]))
        (should (eq (query-tree-parse '(3) data) 'd)))
      (let ((data (json-parse-string
                   "{ \"a\": 1,
                  \"b\": {
                     \"x\": 10,
                     \"y\": [100, 101, 102, 103],
                     \"z\": 30
                  },
                  \"c\": 3
                }")))
        (should (hash-table-p data))
        (should (= (query-tree-parse '("a") data) 1))
        (should (= (query-tree-parse '("b" "x") data) 10))
        (should (= (query-tree-parse '("b" "y" 2) data) 102))
        (should (= (query-tree-parse '(a) data) 1))
        (should (= (query-tree-parse '(b x) data) 10))
        (should (= (query-tree-parse '(b y 2) data) 102))))

    ;; verify query tree
    (ert-deftest query-tree-test ()
      (let ((data (json-parse-string
                   "{ \"a\": 1,
                  \"b\": {
                     \"x\": 10,
                     \"y\": [100, 101, 102, 103],
                     \"z\": 30
                  },
                  \"c\": 3
                }")))
        (should (= (query-tree data 'b 'y 2) 102))))

    (provide 'parse-commit-data)
