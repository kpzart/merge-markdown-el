# merge-markdown

Emacs-Lisp package zum rekursiven Zusammenführen von Markdown-Dateien über Import-Direktiven.

Eine Import-Direktive muss alleine in einer Zeile stehen:

```text
@/path/to/file
```

Relative Pfade werden relativ zur jeweils importierenden Datei aufgelöst. Zyklische Imports werden erkannt und als Fehler gemeldet.

## Verwendung

```elisp
(add-to-list 'load-path "/home/kapuze/projects/AI directives.d/merge-markdown")
(require 'merge-markdown)
```

Interaktiv:

```text
M-x merge-markdown-file-into-buffer
```

Aus Emacs Lisp:

```elisp
(merge-markdown-file-into-buffer "~/docs/main.md" "*merged-markdown*")
```

Nur zu String expandieren:

```elisp
(merge-markdown-expand-file-to-string "~/docs/main.md")
```
