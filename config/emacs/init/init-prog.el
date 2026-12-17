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

;;; LSP
(defvar my/eglot-servers
  '((js-ts-mode         . "typescript-language-server")
    (typescript-ts-mode . "typescript-language-server")
    (tsx-ts-mode        . "typescript-language-server")
    (go-ts-mode         . "gopls")
    (rust-ts-mode       . "rust-analyzer")
    (ruby-ts-mode       . "ruby-lsp")
    ;; Classic modes, used where tree-sitter is unavailable (Emacs 30
    ;; without grammars, or a build without tree-sitter).
    (js-mode            . "typescript-language-server")
    (go-mode            . "gopls")
    (rust-mode          . "rust-analyzer")
    (ruby-mode          . "ruby-lsp")
    (elm-mode           . "elm-language-server"))
  "Major modes in which eglot starts automatically, with the server it needs.")

(defun my/eglot-ensure-if-available ()
  "Start eglot when the language server for this mode is installed."
  (when-let* ((server (alist-get major-mode my/eglot-servers)))
    (when (executable-find server)
      (eglot-ensure))))

(defvar my/format-on-save-modes
  '(typescript-ts-mode tsx-ts-mode go-ts-mode rust-ts-mode)
  "Major modes formatted by the language server before saving.")

(use-package eglot
  :ensure nil
  :hook
  ((prog-mode . my/eglot-ensure-if-available)
   (eglot-managed-mode
    . (lambda ()
        (when (memq major-mode my/format-on-save-modes)
          (add-hook 'before-save-hook #'eglot-format-buffer nil t)))))
  :bind (:map eglot-mode-map
              ("C-c r" . eglot-rename)
              ("C-c a" . eglot-code-actions))
  :custom
  (eglot-autoshutdown t)
  (eglot-events-buffer-config '(:size 0)))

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
