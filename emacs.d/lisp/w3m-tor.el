(with-temp-file config-file ;; Config file path
  (insert
   (string-join
    (mapcar
     (lambda (pair)
       (pcase-let ((`(,key . ,value) pair))
         (format
          "%s %s" ;; Line formatting
          key ;; Key formatting
          (typecase value ;; Value formatting
            (symbolp (symbol-name value))
            (numberp (number-to-string value))
            (stringp value)))))
     pairs ;; The cons list
     )
    "\n")))
`(("proxyAddress" . "0.0.0.0")
  ("allowedClients" . "127.0.0.1")
  ("diskCacheRoot" . ,my/w3m-polipo-cache-dir)
  ("proxyPort" . ,my/w3m-polipo-port)
  ("cacheIsShared" . false)
  ("socksParentProxy" .
   ,(format "%s:%s" "localhost" (number-to-string my/w3m-tor-port)))
  ("socksProxyType" . socks5))

`(("SocksPort" . ,my/w3m-tor-port)
  ("DataDirectory" . ,my/w3m-tor-cache-dir)
  ("ControlPort" . ,(1+ my/w3m-tor-port))
  ("DisableDebuggerAttachment" . 0))

`(("proxyAddress" . "0.0.0.0")
  ("allowedClients" . "127.0.0.1")
  ("diskCacheRoot" . ,my/w3m-polipo-cache-dir)
  ("proxyPort" . ,my/w3m-polipo-port)
  ("cacheIsShared" . false)
  ("socksParentProxy" .
   ,(format "%s:%s" "localhost" (number-to-string my/w3m-tor-port)))
  ("socksProxyType" . socks5))
(setq w3m-command-arguments
   (append w3m-command-arguments
           (list "-o"
              (format
               "http_proxy=http://127.0.0.1:%s/"
               my/w3m-privoxy-port))
           (list "-o"
              (format
               "https_proxy=https://127.0.0.1:%s/"
               my/w3m-privoxy-port))))
(setq my/w3m-tor-process
   (start-process "w3m-tor" "*w3m-tor*" "tor" "-f" my/w3m-tor-conf-file)
   my/w3m-polipo-process
   (start-process "w3m-polipo" "*w3m-polipo*" "polipo" "-c" my/w3m-polipo-conf-file))


(add-to-list 'w3m-no-proxy-domains "127.0.0.1")
(add-to-list 'w3m-no-proxy-domains "localhost")
(add-to-list 'w3m-no-proxy-domains "thinkpad")

(defun my/w3m-add-current-host-to-no-proxy-domains ()
  "Add current host to `w3m-no-proxy-domains'"
  (interactive)
  (when (eq major-mode 'w3m-mode)
    (lexical-let* ((parts (w3m-parse-http-url w3m-current-url))
        (host (elt parts 1)))
      (add-to-list 'w3m-no-proxy-domains host t)
      (w3m-reload-this-page))))

(when (yes-or-no-p "Start polipo and tor for w3m? ")
  (my/w3m-polipo-tor-start-process))
(add-hook 'kill-emacs-hook #'my/w3m-polipo-tor-kill-process)
(provide 'w3m-tor)
