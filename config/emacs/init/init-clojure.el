;;; init-clojure.el --- Clojure  -*- lexical-binding: t; -*-

;;; Commentary:
;;; Code:

(use-package clojure-mode
  :hook ((clojure-mode . subword-mode)
         (clojure-mode . yas-minor-mode))
  :custom
  (clojure-align-forms-automatically t)
  :config
  ;; core.async
  (put-clojure-indent 'go-loop 'defun)
  (put-clojure-indent 'go 'defun)
  ;; compojure
  (define-clojure-indent
   (defroutes 'defun)
   (GET 2) (POST 2) (PUT 2) (DELETE 2) (HEAD 2) (ANY 2)
   (context 2)))

(use-package cider
  :hook ((cider-mode cider-repl-mode) . eldoc-mode)
  :custom
  (nrepl-log-messages nil)
  (cider-repl-pop-to-buffer-on-connect nil)
  (cider-repl-display-in-current-window t)
  (cider-repl-display-help-banner nil)
  (cider-repl-use-clojure-font-lock t)
  (cider-repl-use-pretty-printing t)
  (cider-save-file-on-load t)
  (cider-font-lock-dynamically '(macro core function var))
  (cider-overlays-use-font-lock t))

(use-package clj-refactor
  :hook (clojure-mode . clj-refactor-mode)
  :config (cljr-add-keybindings-with-prefix "C-c C-m"))

(provide 'init-clojure)
;;; init-clojure.el ends here
