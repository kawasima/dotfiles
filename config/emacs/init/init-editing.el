;;; init-editing.el --- General editing behaviour  -*- lexical-binding: t; -*-

;;; Commentary:
;;; Code:

(use-package emacs
  :ensure nil
  :bind (("<next>"  . scroll-up-line)
         ("<prior>" . scroll-down-line))
  :hook (before-save . delete-trailing-whitespace)
  :config
  ;; C-h as backspace everywhere (help is still on <f1>).
  (define-key key-translation-map (kbd "C-h") (kbd "<DEL>"))

  (setq-default indent-tabs-mode nil)
  (setq use-short-answers t
        vc-follow-symlinks t
        make-backup-files nil
        require-final-newline t
        global-auto-revert-non-file-buffers t)

  (auto-compression-mode 1)
  (global-auto-revert-mode 1)
  (save-place-mode 1)
  (savehist-mode 1))

(use-package recentf
  :ensure nil
  :config
  (setq recentf-max-saved-items 1000
        recentf-max-menu-items 15
        recentf-auto-cleanup 'never)
  (add-to-list 'recentf-exclude (recentf-expand-file-name no-littering-var-directory))
  (add-to-list 'recentf-exclude (recentf-expand-file-name no-littering-etc-directory))
  (recentf-mode 1))

(use-package editorconfig          ; built in since Emacs 30
  :ensure nil
  :config (editorconfig-mode 1))

(provide 'init-editing)
;;; init-editing.el ends here
