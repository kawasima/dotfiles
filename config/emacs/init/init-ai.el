;;; init-ai.el --- AI coding assistants in a terminal buffer  -*- lexical-binding: t; -*-

;;; Commentary:
;; Each one is set up only on machines where its CLI is on PATH, so
;; nothing is installed elsewhere.
;;
;;   C-c C   claude-code command map (Claude Code CLI `claude')
;;   C-c G   gemini-cli menu         (Gemini CLI `gemini'; lisp/gemini-cli.el)
;;
;; Upper-case keys because C-c c (org-capture) and C-c g (consult-ripgrep)
;; are taken.

;;; Code:

(when (executable-find "claude")
  (use-package claude-code
    :vc (:url "https://github.com/stevemolitor/claude-code.el" :rev :newest)
    :bind-keymap ("C-c C" . claude-code-command-map)
    :config (claude-code-mode 1)))

(when (executable-find "gemini")
  (use-package eat :defer t)            ; terminal used by gemini-cli
  (use-package gemini-cli
    :ensure nil                         ; local file in lisp/
    :commands (gemini-cli gemini-cli-menu)
    :bind ("C-c G" . gemini-cli-menu)))

(provide 'init-ai)
;;; init-ai.el ends here
