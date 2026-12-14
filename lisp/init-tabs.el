;;; init-tabs.el --- Window-local buffer tabs and layout tabs -*- lexical-binding: t -*-
;;; Code:

(require 'tab-bar)
(require 'tab-line)

;;; Window-local buffer groups

(defun my/tab-line-buffer-group (buffer)
  "Return the tab group for BUFFER."
  (with-current-buffer buffer
    (let ((name (buffer-name)))
      (cond ((derived-mode-p 'dired-mode 'wdired-mode) 'dired)
            ((and (string-prefix-p "*" name)
                  (string-suffix-p "*" name)) 'special)
            (t 'ordinary)))))

(defun my/tab-line-tabs ()
  "Return tabs in the same group as the selected window's buffer."
  (let ((group (my/tab-line-buffer-group (window-buffer))))
    (seq-filter (lambda (buffer)
                  (eq group (my/tab-line-buffer-group buffer)))
                 (tab-line-tabs-fixed-window-buffers))))

(keymap-set tab-line-mode-map "C-<tab>" #'tab-line-switch-to-next-tab)
(keymap-set tab-line-mode-map "C-S-<tab>" #'tab-line-switch-to-prev-tab)
(keymap-set tab-line-mode-map "C-<iso-lefttab>" #'tab-line-switch-to-prev-tab)
(keymap-set tab-line-mode-map "C-<backtab>" #'tab-line-switch-to-prev-tab)

(defun my/tab-line-mouse-move-tab (event)
  "Reorder tabs in one window while retaining our grouped tab list."
  (interactive "e")
  ;; The built-in drag command checks the function's identity, although our
  ;; grouped list uses exactly the same window-local ordering underneath.
  (let ((tab-line-tabs-function #'tab-line-tabs-fixed-window-buffers))
    (tab-line-mouse-move-tab event)))

(global-set-key [tab-line drag-mouse-1] #'my/tab-line-mouse-move-tab)
(defun my/tab-line-tab-name (buffer buffers)
  "Return the index of BUFFER in BUFFERS and its truncated tab name."
  (let ((name (tab-line-tab-name-truncated-buffer buffer buffers)))
    (format "%d %s%s%s"
            (1+ (seq-position buffers buffer))
            name
            (if (and (with-current-buffer buffer (derived-mode-p 'dired-mode))
                     (not (string-suffix-p "/" name)))
                "/" "")
            (if (and (buffer-file-name buffer) (buffer-modified-p buffer)) " *" ""))))

;;; Tab labels and hover feedback

(defvar my/tab-hover-target nil
  "Hovered (WINDOW . BUFFER) or (FRAME . TAB-INDEX), or nil.")

(defun my/update-tab-hover (help)
  "Update both tab rows from native mouse help events, without polling."
  (let ((target (and mouse-highlight (stringp help)
                     (get-text-property 0 'my/tab-hover help))))
    (unless (equal target my/tab-hover-target)
      (dolist (window (list (car my/tab-hover-target) (car target)))
        (when (window-live-p window)
          (set-window-parameter window 'tab-line-cache nil)))
      (setq my/tab-hover-target target)
      (force-mode-line-update t))))

(defun my/install-tab-hover ()
  "Keep hover feedback when Emacs switches tooltip handlers."
  (add-function :before show-help-function #'my/update-tab-hover))

(my/install-tab-hover)
(add-hook 'tooltip-mode-hook #'my/install-tab-hover)

(defun my/tab-line-tab-name-format (tab tabs)
  "Format TAB and apply semantic faces to Dired and unsaved indicators."
  (let* ((buffer (if (bufferp tab) tab (alist-get 'buffer tab)))
         (selected-p (if (bufferp tab)
                         (eq buffer (window-buffer))
                       (alist-get 'selected tab)))
         (target (unless selected-p (cons (selected-window) buffer)))
         (name (if buffer
                   (funcall tab-line-tab-name-function buffer tabs)
                 (alist-get 'name tab)))
         (display-name (string-replace "%" "%%" name))
         (formatted (tab-line-tab-name-format-default tab tabs)))
    (remove-text-properties 0 (length formatted) '(mouse-face nil) formatted)
    ;; Keep the displayed tab selected in every split, even under the mouse.
    (when selected-p
      (put-text-property 0 (length formatted) 'face 'tab-line-tab-current formatted))
    (when (and buffer (not selected-p)
                (with-current-buffer buffer (derived-mode-p 'dired-mode)))
      (add-face-text-property 0 (length display-name)
                              'font-lock-comment-face nil formatted))
    (when (and buffer (buffer-file-name buffer) (buffer-modified-p buffer))
      ;; A warning foreground can be indistinguishable from the selection
      ;; background (e.g. Chyla).  Keep the selected face's color pair.
      (add-face-text-property 0 (length display-name)
                              (if selected-p '(:weight bold) 'warning)
                              nil formatted))
    (when target
      (put-text-property 0 (length display-name) 'help-echo
                         (propertize "Click to select tab" 'my/tab-hover target) formatted)
      (when (equal target my/tab-hover-target)
        (add-face-text-property 0 (length formatted) 'tab-line-highlight nil formatted)))
    ;; Keep the close keymap and raised mouse face over the common background.
    (when (< (length display-name) (length formatted))
      (add-text-properties (length display-name) (length formatted)
                           (list 'face (get-text-property 0 'face formatted)
                                 'help-echo (propertize "Click to close tab" 'my/tab-hover target)
                                 'mouse-face 'tab-line-close-highlight)
                           formatted))
    formatted))

;;; Tab navigation and closing

(defun my/tab-line-switch-to-index (index)
  "Select the tab at one-based INDEX in the current window."
  (interactive "p")
  (if-let* ((buffer (nth (1- index) (my/tab-line-tabs))))
      (switch-to-buffer buffer)
    (user-error "当前标签栏没有第 %d 个标签" index)))
(defun my/tab-line-switch-to-control-shift-index ()
  "Select a tab using the digit from a Ctrl+Shift key event."
  (interactive)
  (let* ((event (event-basic-type last-command-event))
         (index (cond ((and (characterp event) (<= ?1 event ?9))
                       (- event ?1))
                      ((characterp event)
                       (seq-position "!@#$%^&*(" event)))))
    (unless index
      (user-error "无法识别 Ctrl+Shift+数字按键"))
    (my/tab-line-switch-to-index (1+ index))))
(defun my/switch-to-prev-buffer-skip (window buffer _bury-or-kill)
  "Skip BUFFER if it belongs to a different tab group from WINDOW's buffer."
  (not (eq (my/tab-line-buffer-group (window-buffer window))
           (my/tab-line-buffer-group buffer))))
(defun my/tab-line-buffer-shared-p (buffer window)
  "Return non-nil if BUFFER has a tab in any window other than WINDOW.
Include unselected tabs, all buffer groups, and windows on other frames."
  (catch 'shared
    (walk-windows
     (lambda (other)
       (when (and (not (eq other window))
                  (with-selected-window other
                    (memq buffer (tab-line-tabs-window-buffers))))
         (throw 'shared t)))
     'no-minibuf t)
    nil))

(defun my/close-window-buffer (buffer &optional force)
  "Remove BUFFER's tab from this window, preserving all windows.
Kill BUFFER only when no other window has a tab for it.  Ask about unsaved
changes unless FORCE is non-nil; detaching a shared tab never discards edits."
  (let ((window (selected-window)))
    (if (my/tab-line-buffer-shared-p buffer window)
        (progn
          (when (eq buffer (window-buffer window))
            (switch-to-prev-buffer window t)
            (when (eq (window-buffer window) buffer)
              (switch-to-buffer (if (eq buffer (get-buffer "*scratch*"))
                                    (generate-new-buffer "*scratch*")
                                  (get-buffer-create "*scratch*")))))
          (unrecord-window-buffer window buffer)
          (set-window-parameter
           window 'tab-line-buffers
           (delq buffer (window-parameter window 'tab-line-buffers)))
          (set-window-parameter window 'tab-line-cache nil)
          (force-mode-line-update t)
          t)
      (with-current-buffer buffer
        (if (not force)
            (kill-buffer buffer)
          (let ((modified (buffer-modified-p buffer)))
            (unwind-protect
                (progn
                  (set-buffer-modified-p nil)
                  (kill-buffer buffer))
              ;; A query hook can still cancel the kill; preserve its dirty flag.
              (when (buffer-live-p buffer)
                (set-buffer-modified-p modified)))))))))

(defun my/tab-line-close-tab (tab)
  "Remove TAB from this window, killing its buffer only for the last tab."
  (when-let* ((buffer (if (bufferp tab) tab (alist-get 'buffer tab))))
    (my/close-window-buffer buffer)))
(setq tab-line-tabs-function #'my/tab-line-tabs
      tab-line-new-button-show nil
      tab-line-tab-name-function #'my/tab-line-tab-name
      tab-line-tab-name-format-function #'my/tab-line-tab-name-format
      tab-line-separator (propertize "|" 'face 'tab-line)
      tab-line-tab-face-functions nil
      tab-line-close-tab-function #'my/tab-line-close-tab
      switch-to-prev-buffer-skip #'my/switch-to-prev-buffer-skip)

;;; Frame-level layout tabs

(defface my/tab-bar-hover '((t :inherit (tab-line-highlight tab-bar-tab-inactive) :overline nil))
  "Hovered layout tab, using the same colors as a hovered buffer tab.")
(add-to-list 'tab-bar-auto-width-faces 'my/tab-bar-hover)

(defun my/tab-bar-hover-region (name tab _index)
  "Keep Emacs 31's native mouse face on inactive labels only."
  ;; Without a mouse face the native close image raises independently.
  (when-let* ((start (if (eq (car tab) 'current-tab) 0
                       (text-property-any 0 (length name) 'close-tab t name))))
    (remove-text-properties start (length name) '(mouse-face nil) name))
  name)

(when (fboundp 'tab-bar-tab-name-format-mouse-face)
  (add-hook 'tab-bar-tab-name-format-functions #'my/tab-bar-hover-region 90))

(defun my/tab-bar-format-tabs ()
  "Keep the whole tab highlighted across the separate close-button region."
  (let ((items (tab-bar-format-tabs)) (index 0))
    (dolist (item items)
      (when-let* ((help (plist-get (nthcdr 4 item) :help)))
        (cl-incf index)
        (unless (eq (car item) 'current-tab)
          (let ((target (cons (selected-frame) index)))
            (when (equal target my/tab-hover-target)
              ;; Emacs compares menu items with `equal', ignoring face-only changes.
              (setq help (concat "切换到布局：" help))
              (put-text-property 0 (length (nth 2 item)) 'face 'my/tab-bar-hover (nth 2 item)))
            (setf (nthcdr 4 item) (plist-put (nthcdr 4 item) :help
                                            (propertize help 'my/tab-hover target)))))))
    items))

(setq tab-bar-tab-hints t
      tab-bar-separator (propertize "|" 'face 'tab-bar)
      tab-bar-format '(my/tab-bar-format-tabs tab-bar-separator))

(global-tab-line-mode 1)

;;; Shared tab appearance

(defun my/update-tab-edges (frame &optional force)
  "Separate the two tab rows only when both are visible on FRAME."
  (let ((color (and (> (or (frame-parameter frame 'tab-bar-lines) 0) 0)
                    (seq-some (lambda (window)
                                (buffer-local-value 'tab-line-format (window-buffer window)))
                              (window-list frame 'no-minibuf))
                    (face-background 'default frame t))))
    (when (or force (not (equal color (face-attribute 'tab-line :overline frame))))
      (set-face-attribute 'tab-bar frame :underline (and color `(:color ,color :position t)))
      (dolist (face '(tab-line tab-line-tab-current tab-line-tab-inactive
                      tab-line-highlight tab-line-close-highlight))
        (set-face-attribute face frame :overline color)))))

(add-hook 'window-state-change-functions #'my/update-tab-edges)

(defun my/apply-tab-faces ()
  "Match tab styles without changing the space occupied by highlighted tabs."
  (interactive)
  (dolist (face '(tab-line tab-line-tab tab-line-tab-current
                   tab-line-tab-inactive tab-line-tab-modified
                   tab-line-highlight))
    (set-face-attribute face nil :box nil))
  (set-face-attribute 'tab-line-tab-current nil
                      :background "grey85" :foreground "black")
  (let ((dark (eq (frame-parameter nil 'background-mode) 'dark)))
    (set-face-attribute 'tab-line-highlight nil
                        :background (if dark "#505B6B" "#C4D4E5")
                        :foreground (if dark "white" "#18282E") :box nil))
  (set-face-attribute 'tab-line-close-highlight nil
                      :box '(:line-width (-2 . -2) :style released-button))
  (dolist (pair '((tab-bar . tab-line)
                  (tab-bar-tab . tab-line-tab-current)
                  (tab-bar-tab-inactive . tab-line-tab-inactive)))
    (set-face-attribute (car pair) nil :inherit (cdr pair)
                        :background 'unspecified :foreground 'unspecified
                        :height 'unspecified :weight 'unspecified
                        :inverse-video 'unspecified :box nil :overline nil))
  (when-let* ((bg (face-background 'default nil t)))
    (dolist (face '(tab-line tab-line-tab tab-line-tab-inactive
                    tab-bar tab-bar-tab-inactive))
      (set-face-attribute face nil :background bg)))
  (dolist (frame (frame-list)) (my/update-tab-edges frame t))
  (when (facep 'tab-bar-tab-highlight)
    (set-face-attribute 'tab-bar-tab-highlight nil :inherit '(my/tab-bar-hover tab-bar)
                        :background 'unspecified :foreground 'unspecified
                        :overline nil :box nil))
  (tab-line-force-update t))

(defun my/reset-tab-faces ()
  "Clear old direct tab face attributes before loading a theme."
  (dolist (face '(tab-line tab-line-tab tab-line-tab-current
                   tab-line-tab-inactive tab-line-tab-modified
                   tab-line-highlight tab-line-close-highlight
                   tab-bar tab-bar-tab tab-bar-tab-inactive))
    (face-spec-reset-face face)))

(provide 'init-tabs)
;;; init-tabs.el ends here
