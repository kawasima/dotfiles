;;; init-lang.el --- Language-specific settings  -*- lexical-binding: t; -*-

;;; Commentary:
;; Languages with a built-in *-ts-mode (JS/TS, Ruby, Go, Rust, YAML,
;; Dockerfile, JSON, CSS, ...) are switched to it in init-prog.el;
;; only per-language tweaks live here.

;;; Code:

;;; Web
(use-package web-mode
  :mode ("\\.html?\\'" "\\.ftl\\'")
  :custom
  (web-mode-enable-auto-pairing nil)
  (web-mode-markup-indent-offset 2)
  (web-mode-css-indent-offset 2)
  (web-mode-code-indent-offset 2)
  (web-mode-sql-indent-offset 2))

;;; JavaScript / TypeScript
(setq js-indent-level 2
      typescript-ts-mode-indent-offset 2)

(use-package graphql-mode
  :mode ("\\.graphqls?\\'" "\\.gql\\'"))

;;; Go
(dolist (hook '(go-mode-hook go-ts-mode-hook))
  (add-hook hook (lambda () (setq-local tab-width 4))))

;;; Other languages without a built-in tree-sitter mode
(use-package elm-mode     :mode "\\.elm\\'")
(use-package fsharp-mode  :mode "\\.fsx?\\'")
(use-package groovy-mode  :mode ("\\.groovy\\'" "\\.gradle\\'"))
(use-package haml-mode    :mode "\\.haml\\'")
(use-package idris-mode   :mode "\\.idr\\'")
(use-package terraform-mode :mode "\\.tf\\'")

(use-package markdown-mode
  :mode ("\\.\\(?:md\\|markdown\\|mdown\\)\\'" . gfm-mode)
  :custom
  (markdown-command (if (executable-find "pandoc") "pandoc" "markdown"))
  (markdown-fontify-code-blocks-natively t))

(provide 'init-lang)
;;; init-lang.el ends here
