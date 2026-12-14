;;; init-window.el --- Window layouts, popups and buffer movement -*- lexical-binding: t -*-
;;; Code:

;;; Layout history and popups

(use-package winner
  :ensure nil
  :hook (after-init . winner-mode))

(use-package popper
  :ensure t
  :demand t
  :bind (("C-c `" . popper-toggle)
         ("M-`"   . popper-cycle)
         ("C-M-`" . popper-toggle-type))
  :init
  (setq popper-reference-buffers
        '("\\*Messages\\*"
          "Output\\*$"
          "\\*Compile-Log\\*"
          "\\*helpful.*"
          "\\*Symbols\\*"
          "\\*Warnings\\*"
          "\\*Flymake errors\\*"
          "\\*Async Shell Command\\*"
          ;; *eat* is placed by `my/terminal-toggle' (right or bottom);
          ;; Popper's display rule would override that placement.
          help-mode
          compilation-mode
          grep-mode
          occur-mode))
  (setq popper-window-height 0.33)
  :config
   (popper-mode 1)
   (popper-echo-mode 1))

(defun my/popper-buffer-p ()
  "Return non-nil when the current buffer is configured as a Popper buffer."
  (and (bound-and-true-p popper-mode)
       (popper-popup-p (current-buffer))))

(defun my/temporary-window-p ()
  "Return non-nil when the selected window is safe to quit with `q'."
  (or (bound-and-true-p org-capture-mode)
      (my/popper-buffer-p)
      (window-parameter (selected-window) 'window-side)))

(defun my/quit-temporary-window ()
  "Cancel a capture or close the selected temporary window."
  (interactive)
  (if (bound-and-true-p org-capture-mode)
      (org-capture-kill)
    (quit-window nil (selected-window))
    (when (fboundp 'popper--update-popups)
      (popper--update-popups))))

(defun my/evil-quit-temporary-window-or-record-macro ()
  "Close a temporary window with `q', otherwise start an Evil macro."
  (interactive)
  (if (my/temporary-window-p)
      (my/quit-temporary-window)
    (call-interactively #'evil-record-macro)))

;;; Window selection and buffer movement

(use-package ace-window
  :ensure t
  :bind ("M-o" . ace-window)
  :config
  (setq aw-keys '(?a ?s ?d ?f ?g ?h ?j ?k ?l))
  (setq aw-scope 'frame)
  (set-face-attribute 'aw-leading-char-face nil :height 3.0))

(defun my/buffer-move-window-p (window)
  "Return non-nil if WINDOW is an ordinary buffer-move endpoint."
  (and (window-live-p window)
       (not (window-minibuffer-p window))
       (not (window-dedicated-p window))
       (not (window-parameter window 'window-side))
       (not (window-parameter window 'no-other-window))
       (with-current-buffer (window-buffer window)
         (not (or (derived-mode-p 'treemacs-mode)
                  (my/popper-buffer-p))))))

(defun my/move-buffer-to-window ()
  "Move this buffer and tab to another ordinary window in this frame."
  (interactive)
  (require 'ace-window)
  (let* ((source (selected-window))
         (buffer (window-buffer source))
         (point (window-point source))
         (start (window-start source))
         (targets (seq-filter
                   (lambda (window)
                     (and (not (eq window source))
                          (my/buffer-move-window-p window)))
                   (window-list))))
    (unless (my/buffer-move-window-p source)
      (user-error "Move buffers from an ordinary editing window"))
    (unless targets
      (user-error "No other ordinary window in this frame"))
    (let* ((aw-scope 'frame)
           (aw-dispatch-alist nil)
           (target (if (= (length targets) 1)
                       (car targets)
                     (cl-letf (((symbol-function 'aw-window-list)
                                (lambda () targets)))
                       (aw-select " Move buffer to window")))))
      (unless (memq target targets)
        (user-error "No target window selected"))
      (with-selected-window target
        (switch-to-buffer buffer)
        (goto-char point)
        (set-window-start target start)
        (tab-line-tabs-fixed-window-buffers))
      ;; The destination now displays BUFFER, so closing it at the source only
      ;; detaches the tab; the existing shared-buffer logic never kills it.
      (with-selected-window source
        (my/close-current-window-buffer)
        (set-window-parameter source 'tab-line-cache nil))
      (select-window target)
      (force-mode-line-update t))))

;;; Evil window bindings

(with-eval-after-load 'evil
  (define-key evil-normal-state-map (kbd "q")
              #'my/evil-quit-temporary-window-or-record-macro)
  (define-key evil-window-map (kbd "u") 'winner-undo)
  (define-key evil-window-map (kbd "C-r") 'winner-redo)
  (define-key evil-window-map (kbd "o") 'ace-window)
  (define-key evil-window-map (kbd "m") #'my/move-buffer-to-window))

(provide 'init-window)
;;; init-window.el ends here
