;;; init-evil.el --- Vim emulation and compatibility -*- lexical-binding: t -*-
;;; Code:

(use-package vundo
  :ensure t
  :bind ("C-x u" . vundo)
  :config
   (setq vundo-glyph-alist vundo-unicode-symbols))

(defun my/evil-block-insert-without-reindent (original &rest args)
  "Keep rectangular insertions in their selected columns.
Evil replays the insertion on other lines when leaving Insert state.
Electric indentation during that replay can move the inserted text away
from the rectangle, especially when inserting paired delimiters."
  (let ((electric-indent-mode
         (and electric-indent-mode (not evil-insert-vcount))))
    (apply original args)))

(defun my/close-current-window-buffer (&optional force)
  "Close the selected window's buffer without deleting any windows.
If another window has its tab, only detach it here.  Otherwise kill it,
asking about unsaved changes unless FORCE is non-nil."
  (my/close-window-buffer (window-buffer (selected-window)) force))

;;; Cursor presets and blinking

(defvar my/cursor-style 'default
  "Cursor preset: `default' for the usual GUI blinking, or `block'.")

(defvar my/normal-cursor-blinks (unless (eq my/cursor-style 'block) 10)
  "Normal cursor blink count: nil for steady, 0 for infinite, or a positive count.")

(defvar my/insert-cursor-shape (if (eq my/cursor-style 'block) 'box 'bar)
  "Insert cursor shape: `box' or `bar'.")

(defvar my/insert-cursor-blinks (if (eq my/cursor-style 'block) 0 10)
  "Insert cursor blink count: nil for steady, 0 for infinite, or a positive count.")

(defun my/sync-cursor-blinking (&optional state buffer)
  "Apply cursor settings when Evil refreshes STATE in the selected BUFFER."
  (when (eq (get-buffer (or buffer (current-buffer))) (window-buffer))
    (let* ((insertp (eq (or state evil-state) 'insert))
           (blinks (if insertp my/insert-cursor-blinks my/normal-cursor-blinks)))
      (cond
       ((display-graphic-p)
        (when blinks
          (setq blink-cursor-blinks blinks))
        (unless (eq blink-cursor-mode (not (null blinks)))
          (blink-cursor-mode (if blinks 1 -1))))
       ((not noninteractive)
        ;; DECSCUSR supports steady or continuous blinking, but no finite count.
        (let* ((barp (and insertp (eq my/insert-cursor-shape 'bar)))
               (steady-shape (if barp 6 2)))
          (send-string-to-terminal
           (format "\e[%d q" (if (eq blinks 0) (1- steady-shape) steady-shape)))))))))

(defvar my/evil-leader-key "SPC"
  "Key that starts leader bindings in Evil Normal state.")

(defvar my/evil-leader-bindings '(("f" . my/evil-select-buffer-lines))
  "Alist of Normal state leader shortcuts and their commands or keyboard macros.")

;;; Evil states and key bindings

(use-package evil
  :ensure t
  :init
  (setq evil-want-integration t)
  (setq evil-want-keybinding nil)
  (setq evil-undo-system 'undo-redo)
  (setq evil-normal-state-cursor 'box
        evil-insert-state-cursor (if (eq my/insert-cursor-shape 'box) 'box '(bar . 3)))
  (setq evil-normal-state-tag " NORMAL "
        evil-insert-state-tag " INSERT "
        evil-visual-char-tag " VISUAL "
        evil-visual-line-tag " V-LINE "
        evil-visual-screen-line-tag " V-SCREEN "
        evil-visual-block-tag " V-BLOCK "
        evil-replace-state-tag " REPLACE "
        evil-motion-state-tag " MOTION "
        evil-emacs-state-tag " EMACS "
        evil-operator-state-tag " OPERATOR ")
  ;; Retain Vim scrolling in Normal state and Emacs bindings in Insert state.
  (setq evil-want-C-u-scroll t)
  (setq evil-disable-insert-state-bindings t)

  :config
  (advice-add 'evil-refresh-cursor :after #'my/sync-cursor-blinking)
  (evil-mode 1)
  (evil-define-command my/evil-select-buffer-lines ()
    "Select the entire accessible buffer in Visual Line state, like ggVG."
    :repeat nil
    (interactive)
    (evil-goto-first-line nil)
    (evil-visual-line)
    (evil-goto-line nil))
  (evil-set-leader 'normal (kbd my/evil-leader-key))
  (dolist (binding my/evil-leader-bindings)
    (evil-global-set-key 'normal
                         (kbd (concat "<leader> " (car binding)))
                         (cdr binding)))
  (advice-add 'evil-cleanup-insert-state :around
              #'my/evil-block-insert-without-reindent)
   ;; Keep single-buffer Vim quit commands from escalating to frame/Emacs exit.
   (evil-define-command my/evil-close-window-buffer (&optional bang)
     "Close this window's buffer, preserving other windows."
     (interactive "<!>")
     (my/close-current-window-buffer bang))
   (evil-define-command my/evil-write-and-delete-buffer (file &optional bang)
     "Write FILE and delete the current buffer."
     (interactive "<f><!>")
     (evil-write nil nil nil file bang)
      (my/close-current-window-buffer))
   (evil-define-command my/evil-save-modified-and-delete-buffer (file &optional bang)
     "Write FILE when modified, then delete the current buffer."
     (interactive "<f><!>")
     (when (buffer-modified-p)
       (evil-write nil nil nil file bang))
      (my/close-current-window-buffer))
   (evil-ex-define-cmd "q[uit]" #'my/evil-close-window-buffer)
   (evil-ex-define-cmd "wq" #'my/evil-write-and-delete-buffer)
   (evil-ex-define-cmd "x[it]" #'my/evil-save-modified-and-delete-buffer)
   (evil-ex-define-cmd "exi[t]" #'my/evil-save-modified-and-delete-buffer)
   (define-key evil-normal-state-map (kbd "Z Z")
               #'my/evil-save-modified-and-delete-buffer)
   (define-key evil-normal-state-map (kbd "Z Q") #'my/evil-close-window-buffer)
   ;; Window commands never kill buffers or escalate to frame/Emacs exit.
   (define-key evil-window-map (kbd "q") #'delete-window)
   (define-key evil-window-map (kbd "C-q") #'delete-window)
   ;; Limit the tree shortcut to Normal state.
   (define-key evil-normal-state-map (kbd "C-e") #'my/treemacs-toggle-current-project)

   ;; Follow the selected window's tab order rather than global buffer history.
   (define-key evil-normal-state-map (kbd "[ b") #'tab-line-switch-to-prev-tab)
   (define-key evil-normal-state-map (kbd "] b") #'tab-line-switch-to-next-tab)
   (define-key evil-motion-state-map (kbd "[ b") #'tab-line-switch-to-prev-tab)
   (define-key evil-motion-state-map (kbd "] b") #'tab-line-switch-to-next-tab)
   (keymap-unset evil-motion-state-map "C-6")
   (keymap-set evil-motion-state-map "C-=" #'evil-switch-to-windows-last-buffer)
   (dotimes (index 9)
     (let ((index (1+ index)))
       (define-key evil-normal-state-map (kbd (format "C-S-%d" index))
                   (lambda () (interactive) (my/tab-line-switch-to-index index)))
       (define-key evil-motion-state-map (kbd (format "C-S-%d" index))
                   (lambda () (interactive) (my/tab-line-switch-to-index index)))))
   (dolist (key '("!" "@" "#" "$" "%" "^" "&" "*" "("))
     (define-key evil-normal-state-map (kbd (concat "C-" key))
                 #'my/tab-line-switch-to-control-shift-index)
     (define-key evil-motion-state-map (kbd (concat "C-" key))
                 #'my/tab-line-switch-to-control-shift-index))
   ;; Always split to the right or below.
   (define-key evil-window-map (kbd "v") #'split-window-right)
   (define-key evil-window-map (kbd "s") #'split-window-below)
   ;; Use two-character jumps for both navigation and selection.
   (define-key evil-normal-state-map (kbd "s") 'avy-goto-char-2)
   (define-key evil-visual-state-map (kbd "s") 'avy-goto-char-2)
  
  ;; Keep documentation and reference lookups local to Eglot buffers.
  (with-eval-after-load 'eglot
    (evil-define-key 'normal eglot-mode-map
      (kbd "K") #'eldoc
      (kbd "g r") #'xref-find-references)))
  
;;; Terminal face overrides

(defun my/fix-terminal-faces (&optional frame)
  "Apply terminal-only face overrides to FRAME, never to GUI frames."
  (let ((frame (or frame (selected-frame))))
    (when (and (frame-live-p frame) (not (display-graphic-p frame)))
      (let ((theme (car custom-enabled-themes)))
        (if (eq theme 'bluecherry-dark)
            ;; Clear any frame-local overrides left by the previous theme.
            (dolist (face '(region hl-line))
              (face-spec-recalc face frame))
          (let ((chyla-p (eq theme 'chyla-dark)))
            (set-face-attribute 'region frame
                                :background (if chyla-p "#3e4776" "#555555")
                                :foreground (if chyla-p 'unspecified "white"))
            (set-face-attribute 'hl-line frame
                                :background (if chyla-p "#353b45" "#333333")
                                :underline nil)))
        (set-frame-parameter frame 'cursor-color
                             (if (eq theme 'chyla-dark) "#FF9800" "#FF0000"))))))

(add-hook 'tty-setup-hook 'my/fix-terminal-faces)
(add-hook 'after-init-hook 'my/fix-terminal-faces)
(add-hook 'after-make-frame-functions #'my/fix-terminal-faces)

(defun my/refresh-terminal-faces (&rest _)
  "Reapply terminal overrides after enabling a theme."
  (mapc #'my/fix-terminal-faces (frame-list)))
(add-hook 'enable-theme-functions #'my/refresh-terminal-faces)

;;; Evil Collection and editing extensions

(use-package evil-collection
  :ensure t
  :after evil
  :config
  (evil-collection-init)
  ;; Override Unimpaired's global buffer navigation with window-local tabs.
  (evil-collection-define-key 'normal 'evil-collection-unimpaired-mode-map
    "[b" #'tab-line-switch-to-prev-tab
    "]b" #'tab-line-switch-to-next-tab))

(use-package evil-multiedit
  :ensure t
  :commands (evil-multiedit-default-keybinds)
  :init
  (evil-multiedit-default-keybinds))

(use-package evil-surround
  :ensure t
  :init
  (global-evil-surround-mode 1))

(defun my/comment-dwim ()
  "Toggle comments on whole lines touched by the region, or the current line."
  (interactive)
  (let* ((active (use-region-p))
         (beginning (if active (region-beginning) (point)))
         (end (if active (region-end) (point))))
    (save-excursion
      (goto-char beginning)
      (setq beginning (line-beginning-position))
      (goto-char end)
      ;; A region ending at the next line's beginning excludes that line.
      (when (and active (> end beginning) (bolp))
        (backward-char))
      (setq end (line-end-position))
      (comment-or-uncomment-region beginning end))))

(use-package emacs
  :bind* ("C-/" . my/comment-dwim))


;;; Escape and minibuffer bindings

(defun my/minibuffer-keyboard-quit ()
  "Deactivate an active selection, otherwise abort the minibuffer."
  (interactive)
  (if (and delete-selection-mode transient-mark-mode mark-active)
      (setq deactivate-mark t)
    (abort-recursive-edit)))
(define-key evil-normal-state-map [escape] 'keyboard-quit)
(define-key evil-visual-state-map [escape] 'keyboard-quit)
;; Every minibuffer keymap, Vertico's included, inherits this one, so a
;; binding here covers them all.  Keep minibuffer editing independent from
;; global completion and Consult keys.
(dolist (binding '(("<escape>" . my/minibuffer-keyboard-quit)
                   ("C-SPC" . set-mark-command)
                   ("C-a" . move-beginning-of-line)
                   ("C-b" . backward-char)
                   ("C-d" . delete-char)
                   ("C-e" . move-end-of-line)
                   ("C-f" . forward-char)
                   ("C-k" . kill-line)
                   ("C-q" . quoted-insert)
                   ("C-t" . transpose-chars)
                   ("C-w" . backward-kill-word)
                   ("C-u" . universal-argument)
                   ("C-y" . yank)
                   ("C-/" . undo)
                   ("C-_" . undo)
                   ("M-b" . backward-word)
                   ("M-d" . kill-word)
                   ("M-f" . forward-word)
                   ("M-DEL" . backward-kill-word)
                   ("M-t" . transpose-words)
                   ("M-y" . yank-pop)
                   ("C-s" . isearch-forward)))
  (keymap-set minibuffer-local-map (car binding) (cdr binding)))


(provide 'init-evil)
;;; init-evil.el ends here
