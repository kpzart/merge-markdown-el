;;; merge-markdown.el --- Merge markdown files via import directives -*- lexical-binding: t; -*-

;; Copyright (C) 2026

;; Author: kapuze
;; Version: 0.1.0
;; Package-Requires: ((emacs "26.1"))
;; Keywords: markdown, files
;; URL: https://example.invalid/merge-markdown

;;; Commentary:

;; Resolve import directives in markdown-like files.
;;
;; An import directive must be alone on a line and has the form:
;;
;;   @/path/to/file
;;
;; Relative imports are resolved relative to the importing file.
;; Cyclic imports are detected and reported as errors.

;;; Code:

(defgroup merge-markdown nil
  "Merge markdown files via import directives."
  :group 'text
  :prefix "merge-markdown-")

(defcustom merge-markdown-import-regexp "^@\\(.+\\)$"
  "Regexp matching an import directive.
The first regexp group must contain the imported file path."
  :type 'regexp
  :group 'merge-markdown)

(defun merge-markdown--normalize-file (file &optional base-dir)
  "Resolve FILE relative to BASE-DIR and return its canonical path.

Signal an error if FILE is not readable."
  (let ((expanded (expand-file-name file base-dir)))
    (unless (file-readable-p expanded)
      (error "Datei nicht gefunden oder nicht lesbar: %s" expanded))
    (file-truename expanded)))

(defun merge-markdown--cycle-error (file stack)
  "Signal a cyclic import error for FILE in STACK."
  (error "Zyklischer Import erkannt: %s"
         (mapconcat #'identity
                    (append stack (list file))
                    " -> ")))

;;;###autoload
(defun merge-markdown-expand-file-to-string (file &optional base-dir stack)
  "Read FILE and return its content with recursively resolved imports.

Relative imports are resolved relative to the directory of the importing file.

BASE-DIR is used to resolve FILE if FILE is relative.
STACK contains the currently active import chain and is used internally for
cycle detection."
  (let* ((canonical-file (merge-markdown--normalize-file file base-dir))
         (file-dir (file-name-directory canonical-file)))
    (when (member canonical-file stack)
      (merge-markdown--cycle-error canonical-file stack))

    (with-temp-buffer
      (insert-file-contents canonical-file)

      (let ((new-stack (append stack (list canonical-file))))
        (goto-char (point-min))

        (while (re-search-forward merge-markdown-import-regexp nil t)
          (let* ((import-file (match-string-no-properties 1))
                 (beg (line-beginning-position))
                 (end (if (= (line-end-position) (point-max))
                          (line-end-position)
                        (1+ (line-end-position))))
                 (expanded-import
                  (merge-markdown-expand-file-to-string
                   import-file
                   file-dir
                   new-stack)))
            (delete-region beg end)
            (goto-char beg)
            (insert expanded-import))))

      (buffer-string))))

;;;###autoload
(defun merge-markdown-file-into-buffer (file buffer)
  "Read FILE, resolve all import directives recursively and write to BUFFER.

BUFFER is created if necessary and cleared before inserting the expanded
content.

Import directives have the form:

  @/path/to/file

The directive must be alone on a line."
  (interactive
   (list
    (read-file-name "Markdown-Datei: ")
    (read-buffer "Zielbuffer: " "*merged-markdown*")))
  (let* ((file (expand-file-name file))
         (buf (get-buffer-create buffer))
         (content (merge-markdown-expand-file-to-string file)))
    (with-current-buffer buf
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert content)
        (goto-char (point-min))))

    (when (called-interactively-p 'interactive)
      (switch-to-buffer buf))

    buf))

(provide 'merge-markdown)

;;; merge-markdown.el ends here
