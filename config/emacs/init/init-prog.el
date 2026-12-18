;;; init-prog.el --- Common programming tools  -*- lexical-binding: t; -*-

;;; Commentary:
;; tree-sitter, eglot (LSP), flymake, snippets, paredit, magit.

;;; Code:

;;; tree-sitter: use *-ts-mode wherever available.
;;
;; Emacs 31+: `treesit-enabled-modes' switches every mode, and missing
;; grammars are compiled on first use after a prompt (needs git + cc).
;; Emacs 30: switch only the modes below whose grammar is already
;; installed (M-x treesit-install-language-grammar), so a machine
;; without grammars keeps the classic modes instead of erroring.
;; Emacs built without tree-sitter: classic modes throughout.
(defvar my/treesit-modes
  '((javascript js-ts-mode         js-mode javascript-mode)
    (json       json-ts-mode       js-json-mode)
    (typescript typescript-ts-mode "\\.ts\\'")
    (tsx        tsx-ts-mode        "\\.tsx\\'")
    (css        css-ts-mode        css-mode)
    (ruby       ruby-ts-mode       ruby-mode)
    (python     python-ts-mode     python-mode)
    (java       java-ts-mode       java-mode)
    (go         go-ts-mode         "\\.go\\'")
    (gomod      go-mod-ts-mode     "/go\\.mod\\'")
    (rust       rust-ts-mode       "\\.rs\\'")
    (yaml       yaml-ts-mode       "\\.ya?ml\\'")
    (dockerfile dockerfile-ts-mode
                "\\(?:Dockerfile\\(?:\\..*\\)?\\|\\.[Dd]ockerfile\\)\\'"))
  "Emacs 30 only: (LANGUAGE TS-MODE FROM...).
Each FROM is a major mode to remap or a file-name regexp.")

(when (and (fboundp 'treesit-available-p) (treesit-available-p))
  (setq treesit-font-lock-level 4)
  (if (boundp 'treesit-enabled-modes)
      ;; setopt, not setq: `treesit-enabled-modes' applies itself via :set.
      (setopt treesit-enabled-modes t
              treesit-auto-install-grammar 'ask)
    (pcase-dolist (`(,lang ,ts-mode . ,from) my/treesit-modes)
      (when (and (fboundp ts-mode) (treesit-language-available-p lang))
        (dolist (f from)
          (if (stringp f)
              (add-to-list 'auto-mode-alist (cons f ts-mode))
            (add-to-list 'major-mode-remap-alist (cons f ts-mode))))))))

;;; LSP (eglot)
;;
;; eglot starts only when one of the listed servers is on PATH, so machines
;; without a server just get the plain major mode.  Which server eglot
;; actually runs comes from `eglot-server-programs'.
(defvar my/eglot-servers
  '(((js-ts-mode typescript-ts-mode tsx-ts-mode js-mode)
     "typescript-language-server")
    ((go-ts-mode go-mode)               "gopls")
    ((rust-ts-mode rust-mode)           "rust-analyzer")
    ((ruby-ts-mode ruby-mode)           "ruby-lsp" "solargraph")
    ((python-ts-mode python-mode)
     "basedpyright-langserver" "pyright-langserver" "pylsp")
    ((java-ts-mode java-mode)           "jdtls")
    ((clojure-ts-mode clojure-mode)     "clojure-lsp")
    ((css-ts-mode css-mode)             "vscode-css-language-server")
    ((yaml-ts-mode)                     "yaml-language-server")
    ((dockerfile-ts-mode)               "docker-langserver")
    ((bash-ts-mode sh-mode)             "bash-language-server")
    ((terraform-mode)                   "terraform-ls")
    ((elm-mode)                         "elm-language-server"))
  "Major modes in which eglot starts automatically, with the servers
any one of which must be installed.")

(defun my/eglot-ensure-if-available ()
  "Start eglot when a language server for this mode is installed."
  (when-let* ((entry (seq-find (lambda (e) (memq major-mode (car e)))
                               my/eglot-servers)))
    (when (seq-some #'executable-find (cdr entry))
      (eglot-ensure))))

(defvar my/format-on-save-modes
  '(typescript-ts-mode tsx-ts-mode go-ts-mode rust-ts-mode)
  "Major modes formatted by the language server before saving.")

(use-package eglot
  :ensure nil
  :hook
  (((prog-mode yaml-ts-mode) . my/eglot-ensure-if-available)
   (eglot-managed-mode
    . (lambda ()
        (when (memq major-mode my/format-on-save-modes)
          (add-hook 'before-save-hook #'eglot-format-buffer nil t)))))
  :bind (:map eglot-mode-map
              ("C-c r" . eglot-rename)
              ("C-c a" . eglot-code-actions))
  :custom
  (eglot-autoshutdown t)
  (eglot-events-buffer-config '(:size 0))
  :config
  ;; Server settings carried over from the former lsp-mode setup.
  (setq-default eglot-workspace-configuration
                '(:gopls (:analyses (:nilness t :unusedwrite t :unusedparams t))
                  :rust-analyzer (:check (:command "clippy")))))

;;; Debugging (Debug Adapter Protocol; replaces dap-mode)
(use-package dape
  :commands dape)

;;; Diagnostics (replaces flycheck)
(use-package flymake
  :ensure nil
  :hook (prog-mode . flymake-mode)
  :bind (:map flymake-mode-map
              ("M-n" . flymake-goto-next-error)
              ("M-p" . flymake-goto-prev-error))
  :config
  (setq elisp-flymake-byte-compile-load-path load-path))

;;; Snippets
(use-package yasnippet
  :bind (:map yas-minor-mode-map
              ("C-x i i" . yas-insert-snippet)
              ("C-x i n" . yas-new-snippet)
              ("C-x i v" . yas-visit-snippet-file)
              ("C-x i l" . yas-describe-tables)
              ("C-x i g" . yas-reload-all))
  :config (yas-global-mode 1))

;;; Lisp structural editing
(use-package paredit
  :hook ((emacs-lisp-mode lisp-mode lisp-interaction-mode
          clojure-mode clojure-ts-mode cider-repl-mode)
         . enable-paredit-mode)
  :config
  (defun paredit-wrap-round-from-behind ()
    "Wrap the sexp before point in parens and move inside."
    (interactive)
    (forward-sexp -1)
    (paredit-wrap-round)
    (insert " ")
    (forward-char -1)))

;;; Git
(use-package magit
  :bind ("C-x g" . magit-status))

(provide 'init-prog)
;;; init-prog.el ends here
