;;; init-tools.el --- Misc tools  -*- lexical-binding: t; -*-

;;; Commentary:
;;; Code:

(use-package neotree
  :bind ("s-d" . neotree-toggle))

(use-package presentation
  :commands presentation-mode
  :custom (presentation-default-text-scale 8)
  :config (setq scroll-conservatively 1))

(use-package speed-type
  :commands (speed-type-text speed-type-buffer speed-type-region))

;; image+ was dropped: image-mode has built-in zoom (i +, i -, i o).

(provide 'init-tools)
;;; init-tools.el ends here
