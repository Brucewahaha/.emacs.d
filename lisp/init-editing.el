;;; init-editing.el --- General editing and indentation settings -*- lexical-binding: t -*-
;;; Code:

(require 'init-treesitter)
(require 'init-sicp)

;;; Pairing and regular expressions

(electric-pair-mode t)
(defun my/disable-electric-pair-in-minibuffer ()
  "Disable automatic pairing in the minibuffer."
  (electric-pair-local-mode -1))
(add-hook 'minibuffer-setup-hook #'my/disable-electric-pair-in-minibuffer)
(global-hl-line-mode 1)
(add-hook 'prog-mode-hook #'hs-minor-mode)
(add-hook 'prog-mode-hook #'visual-line-mode)
(add-hook 'text-mode-hook #'visual-line-mode)

;; RE Builder accepts regexps directly, without Lisp-string double escaping.
(setq reb-re-syntax 'string)

;;; Indentation and Tab behavior

(defcustom my/indent-width 4
  "Indentation width used when a project states no rule of its own."
  :type 'integer
  :group 'editing)

(defconst my/indent-offset-variables
  '(standard-indent
    c-basic-offset c-ts-mode-indent-offset
    java-ts-mode-indent-offset
    js-indent-level js-switch-indent-offset
    typescript-ts-mode-indent-offset
    json-ts-mode-indent-offset
    css-indent-offset
    sgml-basic-offset html-ts-mode-indent-offset nxml-child-indent
    python-indent-offset
    sh-basic-offset
    rust-indent-offset rust-ts-mode-indent-offset
    go-ts-mode-indent-offset
    ruby-indent-level lua-indent-level
    cperl-indent-level perl-indent-level
    cmake-ts-mode-indent-offset
    yaml-indent-offset)
  "Per-language indentation width variables.
Mixed values across these is the usual cause of one block indenting by a
different amount than its neighbours.  `lisp-indent-offset' is absent on
purpose: Lisp indentation belongs to each form's own indent rule.")

(defun my/apply-indent-width (&optional width)
  "Set `tab-width' and every known language offset to WIDTH."
  (interactive (list (read-number "Indent width: " my/indent-width)))
  (let ((width (or width my/indent-width)))
    (setq-default tab-width width)
    (dolist (variable my/indent-offset-variables)
      (set-default variable width))))

(setq-default indent-tabs-mode nil)
(my/apply-indent-width)

;; Tree-sitter modes indent from the parse tree, which stays correct through
;; nested blocks where CC Mode's heuristics drift.
(setq c-ts-mode-indent-style 'bsd)

;; A CC Mode style overrides `c-basic-offset' when it is applied, so the
;; width has to live inside the style rather than beside it.  Plain "bsd"
;; carries an 8-column offset.
(with-eval-after-load 'cc-mode
  (c-add-style "my-bsd" `("bsd" (c-basic-offset . ,my/indent-width)))
  ;; Match Tree-sitter: indent case and default labels inside the switch.
  (c-add-style "my-bsd-c++" '("my-bsd" (c-offsets-alist . ((case-label . +)))))
  (setq c-default-style
        '((java-mode . "java") (awk-mode . "awk")
          (c++-mode . "my-bsd-c++") (other . "my-bsd"))))

(setq tab-always-indent t)

(defun my/current-indent-width ()
  "Return the current language's effective indentation width."
  (or (seq-some (lambda (variable)
                  (when (and (local-variable-p variable)
                             (boundp variable)
                             (integerp (symbol-value variable))
                             (> (symbol-value variable) 0))
                    (symbol-value variable)))
                my/indent-offset-variables)
      ;; Python displays literal tabs at 8 columns even with 4-space indentation.
      (and (derived-mode-p 'python-base-mode) python-indent-offset)
      tab-width))

(defun my/tab-dwim ()
  "Confirm a Corfu candidate, or insert one indentation unit at point."
  (interactive)
  ;; Evil's Insert-state map takes precedence over Corfu's popup map.
  (if (and (bound-and-true-p completion-in-region-mode)
           (boundp 'corfu--candidates)
           corfu--candidates
           (fboundp 'corfu-insert))
      (corfu-insert)
    (indent-to (+ (current-column) (my/current-indent-width)))))

(defun my/outdent-current-line ()
  "Remove one indentation unit from this line without deleting code."
  (interactive)
  (barf-if-buffer-read-only)
  (let* ((indent (current-indentation))
         (in-indent (<= (current-column) indent))
         (target (max 0 (- indent (my/current-indent-width)))))
    (save-excursion
      (indent-line-to target))
    (when in-indent
      (back-to-indentation))))

(defun my/shift-tab-dwim ()
  "Outdent code, retaining completion and template actions outside code."
  (interactive)
  (cond ((derived-mode-p 'prog-mode)
         (my/outdent-current-line))
        ((and (bound-and-true-p completion-in-region-mode)
              (bound-and-true-p corfu--candidates))
         (corfu-previous))
        (t (smarter-yas-expand-next-field))))

(defun my/setup-prog-indentation ()
  "Configure TAB insertion/completion and Shift-TAB line outdenting."
  (local-set-key (kbd "TAB") #'my/tab-dwim)
  (local-set-key (kbd "<tab>") #'my/tab-dwim)
  (local-set-key (kbd "S-TAB") #'my/shift-tab-dwim)
  (local-set-key (kbd "<backtab>") #'my/shift-tab-dwim)
  (when (fboundp 'evil-local-set-key)
    (evil-local-set-key 'insert (kbd "TAB") #'my/tab-dwim)
    (evil-local-set-key 'insert (kbd "<tab>") #'my/tab-dwim)
    (evil-local-set-key 'insert (kbd "S-TAB") #'my/shift-tab-dwim)
    (evil-local-set-key 'insert (kbd "<backtab>") #'my/shift-tab-dwim)))

(add-hook 'prog-mode-hook #'my/setup-prog-indentation)

(defun my/disable-c-abbrev ()
  "Disable CC Mode keyword expansion."
  (abbrev-mode -1))

(add-hook 'c-mode-common-hook #'my/disable-c-abbrev)

(defun my/c-quiet-punctuation ()
  "Insert colons and semicolons in C/C++ without reindenting the line."
  ;; CC Mode binds electric commands; Tree-sitter uses electric-indent-chars.
  (local-set-key ":" #'self-insert-command)
  (local-set-key ";" #'self-insert-command)
  (setq-local electric-indent-chars
              (seq-remove (lambda (char) (memq char '(?: ?\;)))
                          electric-indent-chars)))

(dolist (hook '(c-mode-hook c++-mode-hook c-ts-mode-hook c++-ts-mode-hook))
  (add-hook hook #'my/c-quiet-punctuation))

;;; Project settings and indentation detection

;; EditorConfig runs last so a project's own rules win over the defaults above.
(use-package editorconfig
  :ensure nil
  :config
  (editorconfig-mode 1))

;; Like VS Code's `editor.detectIndentation': follow an existing file's
;; indentation when neither EditorConfig nor a local variable states one.
;; Emacs 30 applies EditorConfig through directory-local variables.
(defun my/indentation-set-locally-p ()
  "Return non-nil when a project or file rule set this buffer's indentation."
  (seq-some (lambda (variable)
              (or (assq variable dir-local-variables-alist)
                  (assq variable file-local-variables-alist)))
            (cons 'indent-tabs-mode my/indent-offset-variables)))

(defun my/detect-indentation ()
  "Adopt the indentation already used in this file."
  (when (and (derived-mode-p 'prog-mode)
             (not (my/indentation-set-locally-p)))
    (dtrt-indent-mode 1)))

(use-package dtrt-indent
  :ensure t
  :commands dtrt-indent-mode
  :init
  ;; After local variables, and before indent-bars reads the offset.
  (add-hook 'hack-local-variables-hook #'my/detect-indentation 80))

;;; Whitespace and indentation guides

;; Highlight suspicious whitespace, not ordinary spaces.  Display only;
;; never clean up file contents automatically (Makefiles need real tabs).
(use-package whitespace
  :ensure nil
  :hook (prog-mode . whitespace-mode)
  :custom
  (whitespace-style '(face tabs tab-mark
                          space-before-tab space-after-tab)))

(defun my/indent-bars-maybe-enable ()
  "Enable indentation bars after the buffer's indentation is settled."
  (when (derived-mode-p 'prog-mode)
    (indent-bars-mode 1)))

(defun my/indent-bars-scope-at-cursor (original buffer)
  "Query the cursor's character, using the first token for leading whitespace."
  ;; indent-bars 1.0 queries [point-1, point], which selects the enclosing
  ;; block on the first letter of a statement.  Shift only its query point;
  ;; leave the user's cursor and buffer contents untouched.
  (with-current-buffer buffer
    (save-excursion
      (when (<= (current-column) (current-indentation))
        (back-to-indentation))
      (unless (eobp) (forward-char 1))
      (funcall original buffer))))

(with-eval-after-load 'indent-bars-ts
  (advice-add 'indent-bars-ts--update-scope1 :around
              #'my/indent-bars-scope-at-cursor))

(use-package indent-bars
  :ensure t
  :commands indent-bars-mode
  :init
  ;; Run after EditorConfig and file-local variables.
  (add-hook 'hack-local-variables-hook
            #'my/indent-bars-maybe-enable 90)
  :custom
  ;; Character bars replace the space glyph, avoiding colored whitespace
  ;; dots superimposed on graphical stipple bars.
  (indent-bars-prefer-character t)
  (indent-bars-color '(font-lock-comment-face :blend 0.45))
  (indent-bars-color-by-depth nil)
  (indent-bars-width-frac 0.18)
  (indent-bars-pad-frac 0.15)
  (indent-bars-pattern ".")
  (indent-bars-display-on-blank-lines t)
  ;; Without a syntax scope, keep ordinary bars rather than highlighting
  ;; every unrelated block at the same depth throughout the buffer.
  (indent-bars-highlight-current-depth nil)
  (indent-bars-treesit-support t)
  (indent-bars-ts-styling-scope 'in-scope)
  (indent-bars-ts-color '(inherit unspecified))
  (indent-bars-ts-highlight-current-depth
   '(no-inherit :face font-lock-keyword-face :blend 1.0 :width 0.18))
  (indent-bars-treesit-scope-min-lines 2)
  (indent-bars-treesit-scope
    '((c compound_statement for_statement while_statement do_statement
         if_statement switch_statement)
      (cpp compound_statement for_statement for_range_loop while_statement
           do_statement if_statement switch_statement try_statement catch_clause)
      (python block for_statement while_statement if_statement
              with_statement try_statement)
      (rust block for_expression while_expression loop_expression
            if_expression match_expression)
      (javascript statement_block for_statement for_in_statement
                  while_statement do_statement if_statement switch_statement
                  try_statement catch_clause)
      (typescript statement_block for_statement for_in_statement
                  while_statement do_statement if_statement switch_statement
                  try_statement catch_clause)
      (tsx statement_block for_statement for_in_statement
           while_statement do_statement if_statement switch_statement
           try_statement catch_clause)
      (go block for_statement if_statement expression_switch_statement
          type_switch_statement select_statement))))

(use-package move-text
  :ensure t
  :commands (move-text-up move-text-down)
  :bind (:map prog-mode-map
              ("M-<up>" . move-text-up)
              ("M-<down>" . move-text-down))
  :init
  ;; Paredit keeps these keys in Insert state; code movement wins in the
  ;; Normal and Visual states where line/region operations are expected.
  (with-eval-after-load 'evil
    (evil-define-key '(normal visual) prog-mode-map
      (kbd "M-<up>") #'move-text-up
      (kbd "M-<down>") #'move-text-down)))

;; Typing replaces the active region.
(use-package delsel
  :ensure nil
  :hook (after-init . delete-selection-mode))

;;; Auto-save and numbered backups

(defconst my/auto-save-directory
  (expand-file-name "auto-save/" user-emacs-directory))
(defconst my/backup-directory
  (expand-file-name "backups/" user-emacs-directory))
(make-directory my/auto-save-directory t)
(make-directory my/backup-directory t)
(setq auto-save-timeout 15
      auto-save-interval 200
      auto-save-file-name-transforms
      `((".*" ,my/auto-save-directory t))
      auto-save-list-file-prefix
      (expand-file-name ".saves-" my/auto-save-directory)
      backup-directory-alist `(("." . ,my/backup-directory))
      version-control t
      kept-new-versions 10
      kept-old-versions 5
      delete-old-versions t
      backup-by-copying t
      backup-by-copying-when-linked t)

(provide 'init-editing)
;;; init-editing.el ends here
