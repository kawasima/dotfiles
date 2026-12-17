;;; init-japanese.el --- Locale and Japanese input  -*- lexical-binding: t; -*-

;;; Commentary:
;; mozc needs the `emacs-mozc' helper binary (AUR: emacs-mozc).

;;; Code:

(set-language-environment "Japanese")
(prefer-coding-system 'utf-8)

(use-package mozc
  :if (executable-find "mozc_emacs_helper")
  :bind ("C-o" . toggle-input-method)
  :custom
  (default-input-method "japanese-mozc")
  (mozc-candidate-style 'overlay)
  :config
  (set-face-attribute 'mozc-cand-overlay-even-face nil
                      :foreground "snow1" :background "MediumBlue" :underline nil)
  (set-face-attribute 'mozc-cand-overlay-odd-face nil
                      :foreground "snow1" :background "MediumBlue" :underline nil)
  (set-face-attribute 'mozc-cand-overlay-focused-face nil
                      :background "MediumBlue" :foreground "orange1" :underline nil))

(provide 'init-japanese)
;;; init-japanese.el ends here
