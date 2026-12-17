;;; init-notes.el --- Notes with Denote  -*- lexical-binding: t; -*-

;;; Commentary:
;; Notes live in ~/notes as Markdown with YAML front matter, which
;; Obsidian and most Markdown apps also understand.
;; File names: 20261209T120000--title__tag1_tag2.md
;;
;; Keys (prefix C-c n):
;;   n new note       r rename (title/tags)   l insert link
;;   b backlinks      f find note             g grep notes
;;   d dired          k add/remove tags

;;; Code:

(use-package denote
  :hook ((dired-mode . denote-dired-mode)
         (after-init . denote-rename-buffer-mode))
  :bind (("C-c n n" . denote)
         ("C-c n r" . denote-rename-file-using-front-matter)
         ("C-c n R" . denote-rename-file)
         ("C-c n k" . denote-rename-file-keywords)
         ("C-c n l" . denote-link)
         ("C-c n L" . denote-add-links)
         ("C-c n b" . denote-backlinks)
         ("C-c n d" . denote-dired))
  :custom
  (denote-directory (expand-file-name "~/notes/"))
  (denote-file-type 'markdown-yaml)
  (denote-known-keywords '())
  (denote-infer-keywords t)
  (denote-sort-keywords t)
  (denote-prompts '(title keywords))
  ;; Tolerate notes edited outside Emacs (phone, Obsidian).
  (denote-excluded-directories-regexp "\\(?:\\.obsidian\\|\\.trash\\|\\.stversions\\)")
  :config
  (make-directory denote-directory t))

;; Extra Markdown commands, e.g. converting denote: links to plain
;; file paths for apps that don't understand them.
(use-package denote-markdown
  :after denote)

(use-package consult-denote
  :after denote
  :bind (("C-c n f" . consult-denote-find)
         ("C-c n g" . consult-denote-grep))
  :config (consult-denote-mode 1))

(provide 'init-notes)
;;; init-notes.el ends here
