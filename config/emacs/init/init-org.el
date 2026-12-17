;;; init-org.el --- Org mode  -*- lexical-binding: t; -*-

;;; Commentary:
;;; Code:

(use-package org
  :ensure nil                           ; use the bundled version
  :bind (("C-c l" . org-store-link)
         ("C-c c" . org-capture)
         ("C-c a" . org-agenda)
         ("C-c b" . org-switchb)
         ("C-c j" . org-clock-goto)
         :map org-mode-map
         ("C-c C-w" . org-refile)
         ("C-c C-x C-o" . org-clock-out)))

;; Replaces org-bullets.
(use-package org-modern
  :hook ((org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda)))

(provide 'init-org)
;;; init-org.el ends here
