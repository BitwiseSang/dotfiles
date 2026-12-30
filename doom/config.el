(setq user-full-name "Maxwell Sang"
      user-mail-address "135348362+BitwiseSang@users.noreply.github.com")

(setq doom-theme 'doom-nord)

(defvar my/heading-font "IBM Plex Serif"
  "Font family used for org headings and the document title.")

(setq doom-font (font-spec :family "JetBrains Mono Nerd Font" :size 18 :weight 'regular)
      doom-variable-pitch-font (font-spec :family "IBM Plex Sans" :size 19))

(setq display-line-numbers-type 'relative)

(after! indent-bars
  (setq indent-bars-prefer-character nil
        indent-bars-treesit-support nil
        indent-bars-highlight-current-depth nil
        indent-bars-color-by-depth nil))

(after! evil
  (setq evil-normal-state-cursor  'box
        evil-insert-state-cursor  'bar
        evil-visual-state-cursor  'box
        evil-replace-state-cursor 'hbar))

(add-to-list 'default-frame-alist '(alpha-background . 85))

(global-visual-line-mode t)

;; If you want to be able to navigate wrapped visual lines as if they're not wrapped.
;;(map! :nv "j" #'evil-next-visual-line
      ;;:nv "k" #'evil-previous-visual-line)

(setq confirm-kill-emacs nil)

(setq initial-buffer-choice t
      initial-scratch-message "")

(when-let ((bash (executable-find "bash")))
  (setq shell-file-name bash))

(when-let ((fish (executable-find "fish")))
  (setq-default vterm-shell fish
                explicit-shell-file-name fish))

(map! :leader
      :desc "Comment line" "-" #'comment-line)

(setq org-directory "~/org/")

(setq org-modern-table t
      org-modern-table-vertical 1) ; vertical line width in pixels

(after! org
  (custom-set-faces!
    `(org-document-title :family ,my/heading-font :height 1.7 :weight bold :underline t)
    `(org-level-1 :inherit outline-1 :family ,my/heading-font :height 1.5  :weight bold)
    `(org-level-2 :inherit outline-2 :family ,my/heading-font :height 1.3  :weight bold)
    `(org-level-3 :inherit outline-3 :family ,my/heading-font :height 1.15 :weight semi-bold)
    `(org-level-4 :inherit outline-4 :family ,my/heading-font :height 1.05 :weight semi-bold)
    `(org-level-5 :inherit outline-5 :family ,my/heading-font :height 1.0)
    `(org-level-6 :inherit outline-6 :family ,my/heading-font :height 1.0)
    `(org-level-7 :inherit outline-7 :family ,my/heading-font :height 1.0)
    `(org-level-8 :inherit outline-8 :family ,my/heading-font :height 1.0)))

(add-hook 'org-mode-hook #'variable-pitch-mode)

(after! org
  (custom-set-faces!
    '(org-block :inherit fixed-pitch)
    '(org-code :inherit fixed-pitch)
    '(org-verbatim :inherit fixed-pitch)
    '(org-table :inherit fixed-pitch)
    '(org-formula :inherit fixed-pitch)
    '(org-meta-line :inherit fixed-pitch)
    '(org-checkbox :inherit fixed-pitch)
    '(org-drawer :inherit fixed-pitch)
    '(org-special-keyword :inherit fixed-pitch)
    '(org-property-value :inherit fixed-pitch)
    '(org-indent :inherit (org-hide fixed-pitch))))

(after! org
  (setq org-hide-emphasis-markers t
        org-pretty-entities t
        ;; org-ellipsis " ▾"
        org-startup-folded 'show2levels
        org-startup-with-inline-images t
        org-image-actual-width '(600)
        org-auto-align-tags nil)  ; org-modern handles tag alignment

  (add-hook 'org-mode-hook (lambda () (setq-local line-spacing 0.15))))

(add-hook 'org-mode-hook #'hl-todo-mode)

(after! org
  (require 'org-tempo)
  (dolist (tpl '(("el" . "src emacs-lisp")
                 ("ts" . "src typescript")
                 ("py" . "src python")
                 ("sh" . "src sh")))
    (add-to-list 'org-structure-template-alist tpl)))

(after! org
  (setq org-todo-keywords
        '((sequence "TODO(t)" "NEXT(n)" "WAIT(w@/!)" "|" "DONE(d!)" "CANCELLED(c@)"))
        org-log-done 'time
        org-log-into-drawer t))

(setq org-roam-directory (file-truename "~/org/"))

(after! org-roam
  ;; Informative completion: title on the left, tags on the right
  (setq org-roam-node-display-template
        (concat "${title:*} " (propertize "${tags:10}" 'face 'org-tag)))
  (org-roam-db-autosync-mode)
  (require 'org-roam-protocol))

(map! "C-c n l" #'org-roam-buffer-toggle
      "C-c n f" #'org-roam-node-find
      "C-c n g" #'org-roam-graph
      "C-c n i" #'org-roam-node-insert
      "C-c n c" #'org-roam-capture
      ;; Dailies
      "C-c n j" #'org-roam-dailies-capture-today)

;; Make sure Emacs can find Bun's global binaries (tsgo lives here)
(add-to-list 'exec-path (expand-file-name "~/.bun/bin"))
(setenv "PATH" (concat (expand-file-name "~/.bun/bin") ":" (getenv "PATH")))

;; Route all TS/JS buffers to tsgo instead of typescript-language-server
(after! eglot
  (add-to-list 'eglot-server-programs
               '((typescript-ts-mode tsx-ts-mode js-ts-mode
                  typescript-mode js-mode)
                 . ("tsgo" "--lsp" "-stdio"))))

(add-hook! '(typescript-ts-mode-hook tsx-ts-mode-hook js-ts-mode-hook)
  (unless (executable-find "tsgo")
    (message "tsgo not found on exec-path. Run: bun add -g @typescript/native-preview")))
