;;; init-java.el --- Java  -*- lexical-binding: t; -*-

;;; Commentary:
;; java-ts-mode is picked in init-prog.el when its grammar is available,
;; and eglot starts there when jdtls is on PATH.  See java-setup.md for
;; installing jdtls and google-java-format.
;;
;; Keys (Java buffers only, prefix C-c j):
;;   i organize imports   r rename          f format (google-java-format)
;;   t test at point      T all tests       c compile          d debug

;;; Code:

(require 'project)

;;; jdtls keeps its configuration and per-workspace index in the cache dir.
(defvar my/jdtls-cache-dir
  (expand-file-name "jdtls" (or (getenv "XDG_CACHE_HOME") "~/.cache"))
  "Directory for jdtls configuration and workspace data.")

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               `((java-mode java-ts-mode)
                 . ("jdtls"
                    "-configuration" ,(expand-file-name "config" my/jdtls-cache-dir)
                    "-data" ,(expand-file-name "workspace" my/jdtls-cache-dir)))))

;;; google-java-format (optional; formats on save when installed)
(defvar google-java-format-executable "google-java-format"
  "Name or path of the google-java-format executable.")

(defun google-java-format-buffer ()
  "Format the current buffer with google-java-format."
  (interactive)
  (when (and (derived-mode-p 'java-mode 'java-ts-mode)
             (executable-find google-java-format-executable))
    (let ((tmpfile (make-temp-file "google-java-format" nil ".java"))
          (coding-system-for-read 'utf-8)
          (coding-system-for-write 'utf-8))
      (unwind-protect
          (progn
            (write-region nil nil tmpfile nil 'silent)
            (if (zerop (call-process google-java-format-executable nil nil nil
                                     "--replace" tmpfile))
                (insert-file-contents tmpfile nil nil nil t)
              (message "google-java-format failed")))
        (delete-file tmpfile)))))

(define-minor-mode google-java-format-on-save-mode
  "Format Java code with google-java-format before saving."
  :lighter " GJF"
  (if google-java-format-on-save-mode
      (add-hook 'before-save-hook #'google-java-format-buffer nil t)
    (remove-hook 'before-save-hook #'google-java-format-buffer t)))

(defun my/java-maybe-format-on-save ()
  "Enable `google-java-format-on-save-mode' if the formatter is installed."
  (when (executable-find google-java-format-executable)
    (google-java-format-on-save-mode 1)))

;;; Build tool commands (Maven / Gradle, preferring the project's wrapper)
(defun java-project-root ()
  "Root of the current Java project."
  (or (locate-dominating-file default-directory "pom.xml")
      (locate-dominating-file default-directory "build.gradle")
      (locate-dominating-file default-directory "build.gradle.kts")
      (when-let* ((project (project-current))) (project-root project))))

(defun my/java--build-command (maven gradle)
  "Return MAVEN or GRADLE command for the project at `default-directory'."
  (cond ((file-exists-p "pom.xml")
         (concat (if (file-executable-p "mvnw") "./mvnw" "mvn") " " maven))
        ((or (file-exists-p "build.gradle") (file-exists-p "build.gradle.kts"))
         (concat (if (file-executable-p "gradlew") "./gradlew" "gradle") " " gradle))))

(defun my/java--compile (maven gradle)
  "Run MAVEN or GRADLE task at the project root."
  (if-let* ((root (java-project-root)))
      (let* ((default-directory root)
             (command (my/java--build-command maven gradle)))
        (if command (compile command) (message "Unknown project type")))
    (message "No project root found")))

(defun java-run-test-at-point ()
  "Run the test method at point."
  (interactive)
  (require 'which-func)
  (let* ((class (file-name-base (buffer-file-name)))
         (fn (which-function))
         ;; which-function may return "Class.method"; keep the method.
         (method (and fn (car (last (split-string fn "\\."))))))
    (my/java--compile (format "test -Dtest=%s%s" class (if method (concat "#" method) ""))
                      (format "test --tests %s%s" class (if method (concat "." method) "")))))

(defun java-run-all-tests ()
  "Run all tests of the project."
  (interactive)
  (my/java--compile "test" "test"))

(defun java-compile-project ()
  "Compile the project."
  (interactive)
  (my/java--compile "compile" "build"))

;;; Keys: defined in each mode map, so their own parents stay intact.
(defun my/java-define-keys (map)
  "Add the C-c j bindings to MAP."
  (define-key map (kbd "C-c j i") #'eglot-code-action-organize-imports)
  (define-key map (kbd "C-c j r") #'eglot-rename)
  (define-key map (kbd "C-c j f") #'google-java-format-buffer)
  (define-key map (kbd "C-c j t") #'java-run-test-at-point)
  (define-key map (kbd "C-c j T") #'java-run-all-tests)
  (define-key map (kbd "C-c j c") #'java-compile-project)
  (define-key map (kbd "C-c j d") #'dape))

(with-eval-after-load 'cc-mode
  (my/java-define-keys java-mode-map))
(with-eval-after-load 'java-ts-mode
  (my/java-define-keys java-ts-mode-map))

(dolist (hook '(java-mode-hook java-ts-mode-hook))
  (add-hook hook #'my/java-maybe-format-on-save))

(provide 'init-java)
;;; init-java.el ends here
