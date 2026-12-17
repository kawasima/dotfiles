;;; early-init.el --- Loaded before package.el and the first frame  -*- lexical-binding: t; -*-

;;; Commentary:
;; Only things that must happen before the GUI frame or package system
;; is initialised belong here.

;;; Code:

;; Speed up startup: relax GC during init, restore it afterwards.
(setq gc-cons-threshold most-positive-fixnum)
(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold (* 64 1024 1024))))

;; Larger reads from subprocesses (LSP servers).
(setq read-process-output-max (* 4 1024 1024))

;; Native compilation: stay quiet about warnings from third-party packages.
(setq native-comp-async-report-warnings-errors 'silent)

;; Frame UI: disable before the first frame is drawn to avoid flicker.
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)
(setq frame-inhibit-implied-resize t
      inhibit-startup-screen t)

;;; early-init.el ends here
