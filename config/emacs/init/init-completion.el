;;; init-completion.el --- Minibuffer and in-buffer completion  -*- lexical-binding: t; -*-

;;; Commentary:
;; vertico + orderless + marginalia + consult replace helm;
;; corfu replaces company.  Key bindings follow the old helm setup.

;;; Code:

;;; Minibuffer
(use-package vertico
  :init (vertico-mode 1)
  :custom (vertico-cycle t))

(use-package vertico-directory
  :ensure nil                           ; ships with vertico
  :after vertico
  :bind (:map vertico-map
              ("RET"   . vertico-directory-enter)
              ("DEL"   . vertico-directory-delete-char)
              ("M-DEL" . vertico-directory-delete-word)))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :init (marginalia-mode 1))

(use-package consult
  :bind (("C-x b"   . consult-buffer)
         ("C-x f"   . consult-recent-file)
         ("C-c y"   . consult-yank-pop)
         ("M-y"     . consult-yank-pop)
         ("C-c m"   . consult-man)
         ("C-c o"   . consult-line)
         ("C-c i"   . consult-imenu)
         ("C-c g"   . consult-ripgrep)
         ("M-g g"   . consult-goto-line)
         ("M-g f"   . consult-flymake))
  :custom
  (xref-show-xrefs-function #'consult-xref)
  (xref-show-definitions-function #'consult-xref))

(use-package embark
  :bind (("C-." . embark-act)
         ("C-;" . embark-dwim)))

(use-package embark-consult
  :after (embark consult)
  :hook (embark-collect-mode . consult-preview-at-point-mode))

;;; In-buffer
(use-package corfu
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.2)
  (corfu-cycle t)
  :init
  (global-corfu-mode 1)
  (corfu-history-mode 1)
  (corfu-popupinfo-mode 1))

(use-package cape
  :init
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-dabbrev))

(provide 'init-completion)
;;; init-completion.el ends here
