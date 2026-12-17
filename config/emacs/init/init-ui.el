;;; init-ui.el --- Appearance  -*- lexical-binding: t; -*-

;;; Commentary:
;;; Code:

(use-package emacs
  :ensure nil
  :config
  (unless (display-graphic-p)
    (menu-bar-mode -1))
  (display-time-mode 1)
  (column-number-mode 1)
  (global-display-line-numbers-mode 1)
  (pixel-scroll-precision-mode 1)

  ;; Hide minor-mode lighters in the mode line (built in since Emacs 31;
  ;; replaces diminish).
  (when (boundp 'mode-line-collapse-minor-modes)
    (setopt mode-line-collapse-minor-modes t))

  ;; Show matching parens.
  (setq show-paren-style 'mixed
        show-paren-context-when-offscreen 'overlay)
  (set-face-attribute 'show-paren-match nil
                      :background "gray10" :foreground "SkyBlue" :underline nil)

  ;; Buffer names: foo<dir1>, foo<dir2>
  (setq uniquify-buffer-name-style 'post-forward-angle-brackets))

;; No line numbers in shells, terminals, etc.
(dolist (hook '(eshell-mode-hook shell-mode-hook term-mode-hook
                vterm-mode-hook org-mode-hook neotree-mode-hook))
  (add-hook hook (lambda () (display-line-numbers-mode -1))))

(use-package which-key            ; built in since Emacs 30
  :ensure nil
  :config (which-key-mode 1))

(use-package rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode))

(provide 'init-ui)
;;; init-ui.el ends here
