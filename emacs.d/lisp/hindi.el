(load-library "quail/indian")
(set-fontset-font "fontset-standard"
		          (cons (decode-char 'ucs ?\x0900) (decode-char 'ucs ?\x097F))
		          "-freetype-untitled-medium-r-normal--33-240-100-100-p-163-iso10646.indian-1")
(set-fontset-font "fontset-standard"
		          (cons (indian-glyph-char 0 'devanagari) (indian-glyph-char 255 'devanagari))
		          "-freetype-dv ttsuresh-medium-r-normal-33-240-100-100-p-119-devanagari-cdac")
(toggle-input-method)
;; (with-eval-after-load 'ind-util
;;   (remhash "\u0929\u094d" (car indian-dev-itrans-v5-hash))
;;   (remhash "nh" (cdr indian-dev-itrans-v5-hash))
;;   (maphash (lambda (key val)
;;              (if (string-match-p "^ld" key)
;;                  (remhash key (cdr indian-dev-itrans-v5-hash))))
;;            (cdr indian-dev-itrans-v5-hash))
;;   (maphash (lambda (key val)
;;              (when (string-match-p "^\u0929" key)
;;                (remhash key (car indian-dev-itrans-v5-hash))))
;;            (car indian-dev-itrans-v5-hash))
;;   (maphash (lambda (key val)
;;              (when (string-match-p "^nh" key)
;;                (remhash key (cdr indian-dev-itrans-v5-hash))))
;;            (cdr indian-dev-itrans-v5-hash))
;;   (mapc (lambda (elt)
;;           (let ((lat (car elt))
;;                 (dev (cdr elt)))
;;             (puthash dev lat
;;                      (car indian-dev-itrans-v5-hash))
;;             (puthash lat dev
;;                      (cdr indian-dev-itrans-v5-hash))))
;;         '(("nh"  . "\u0928\u094d\u0939\u094d")
;;           ("nha" . "\u0928\u094d\u0939") ("nhaa" . "\u0928\u094d\u0939\u093e") ("nhA" . "\u0928\u094d\u0939\u093e")
;;           ("nhi" . "\u0928\u094d\u0939\u093f") ("nhii" . "\u0928\u094d\u0939\u0940") ("nhI" . "\u0928\u094d\u0939\u0940")
;;           ("nhu" . "\u0928\u094d\u0939\u0941") ("nhuu" . "\u0928\u094d\u0939\u0942") ("nhU" . "\u0928\u094d\u0939\u0942")
;;           ("nhe" . "\u0928\u094d\u0939\u0947") ("nhai" . "\u0928\u094d\u0939\u0948")

;;           ("ld"  . "\u0932\u094d\u0926\u094d")
;;           ("lda" . "\u0932\u094d\u0926") ("ldaa" . "\u0932\u094d\u0926\u093e") ("ldA" . "\u0932\u094d\u0926\u093e")
;;           ("ldi" . "\u0932\u094d\u0926\u093f") ("ldii" . "\u0932\u094d\u0926\u0940") ("ldI" . "\u0932\u094d\u0926\u0940")
;;           ("ldu" . "\u0932\u094d\u0926\u0941") ("lduu" . "\u0932\u094d\u0926\u0942") ("ldU"  . "\u0932\u094d\u0926\u0942")
;;           ("lde" . "\u0932\u094d\u0926\u0947") ("ldai" . "\u0932\u094d\u0926\u0948"))))
(quail-define-inscript-package
 indian-dev-base-table inscript-dev-keytable
 "devanagari-inscript" "Devanagari" "DevIS"
 "Devanagari keyboard Inscript.")
