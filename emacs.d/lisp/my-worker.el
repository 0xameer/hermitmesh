;;; -*- lexical-binding: t; -*-

;; emacs -Q --batch -L path/to/aio -l example.el

(require 'aio)

(defun hasher (n)
  "Run 100,000 iterations of SHA-256."
  (let ((s (prin1-to-string n)))
    (dotimes (_ 100000)
      (thread-yield)
      (setf s (secure-hash 'sha256 s)))
    s))

(let* ((n 20)
       (promises (cl-loop for i from 1 to n
                          for promise = (aio-promise)
                          for func = (let ((x i)
                                           (p promise))
                                       (lambda ()
                                         (let* ((result (cons x (hasher x)))
                                                (value (lambda () result)))
                                           (aio-resolve p value))))
                          do (make-thread func)
                          collect promise))
       (select (aio-make-select promises)))
  (aio-wait-for
   (aio-with-async
     (dotimes (_ n)
       (let ((promise (aio-await (aio-select select))))
         (cl-destructuring-bind (i . hash) (aio-await promise)
           (princ (format "%-3d%s\n" i hash))))))))
