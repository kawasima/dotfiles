;;; init.el --- Emacs configuration  -*- lexical-binding: t; -*-

;;; Commentary:
;; Requires Emacs 30+ (tested on 31); Emacs 31-only features are guarded.
;; Packages are installed on demand from GNU ELPA / NonGNU ELPA / MELPA
;; via the built-in `use-package'.

;;; Code:

;; Machine-local settings (proxy etc.), gitignored; skipped if missing.
;; Loaded first so that a proxy applies to package downloads too.
(load (expand-file-name "local" user-emacs-directory) 'noerror 'nomessage)

;;; Package management
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(setq package-archive-priorities '(("gnu" . 10) ("nongnu" . 5) ("melpa" . 1)))

(require 'use-package)
(setq use-package-always-ensure t
      use-package-expand-minimally t)

;; Keep ~/.config/emacs clean: state goes to var/, config to etc/.
;; Must be loaded before any other package.
(use-package no-littering
  :demand t
  :config
  (no-littering-theme-backups))

;; Customize writes here instead of appending to init.el.
(setq custom-file (no-littering-expand-var-file-name "custom.el"))
(load custom-file 'noerror 'nomessage)

(add-to-list 'load-path (expand-file-name "init" user-emacs-directory))
(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))

;; A GUI Emacs started from the macOS Dock does not inherit the shell's
;; PATH, so language servers, rg etc. would not be found.  Must run
;; before modules that call `executable-find' at load time.
;; (`when' rather than :if, which would still install it everywhere.)
(when (and (eq system-type 'darwin) (display-graphic-p))
  (use-package exec-path-from-shell
    :config (exec-path-from-shell-initialize)))

;;; Modules
(require 'init-ui)
(require 'init-editing)
(require 'init-japanese)
(require 'init-completion)
(require 'init-prog)
(require 'init-lang)
(require 'init-clojure)
(require 'init-java)
(require 'init-org)
(require 'init-notes)
(require 'init-tools)
(require 'init-ai)

;;; init.el ends here
