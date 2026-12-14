;;; init-completion.el --- In-buffer completion and snippets -*- lexical-binding: t -*-
;;; Code:

(use-package corfu
  :ensure t
  :hook (after-init . global-corfu-mode)
  :bind (("C-c t c" . global-corfu-mode)
         :map corfu-map
               ("M-q" . corfu-quick-complete)
               ("C-n" . corfu-next)
               ("C-p" . corfu-previous)
               ("RET" . nil)
               ("M-RET" . corfu-insert)
               ("TAB" . corfu-insert)
               ([tab] . corfu-insert)
               ("S-TAB" . my/shift-tab-dwim)
               ([backtab] . my/shift-tab-dwim))
  :config
  (defun my/corfu-use-basic-completion ()
    "Use inexpensive prefix matching for in-buffer completion.
Keep category defaults so Eglot can accept server-filtered fuzzy and
camel-case matches without filtering them a second time."
    (setq-local completion-styles '(basic)))
  (add-hook 'corfu-mode-hook #'my/corfu-use-basic-completion)

  (add-hook 'eshell-mode-hook
            (lambda ()
              (setq-local corfu-auto nil)))

  :custom
  (global-corfu-minibuffer nil)
  (corfu-cycle t)
  (corfu-auto t)
  (corfu-auto-delay 0.2)
  (corfu-auto-prefix 2)
  (corfu-preselect 'first)
  (corfu-preview-current nil))

;; Text modes add ispell word completion buffer-locally; keep it out of Corfu.
(setq text-mode-ispell-word-completion nil)

(use-package cape
  :ensure t
  :custom
  ;; Keep fallback word completion bounded even with many source files open.
  (cape-dabbrev-buffer-function #'current-buffer)
  :init
  ;; `completion-at-point-functions' may become buffer-local.  Updating its
  ;; default hook ensures buffers created after startup inherit Cape.
  (dolist (function '(cape-file cape-dabbrev cape-keyword))
    (add-hook 'completion-at-point-functions function)))

(use-package yasnippet
  :ensure t
  :hook ((after-init . yas-reload-all)
         ((prog-mode LaTeX-mode org-mode) . yas-minor-mode))
  :bind (:map yas-minor-mode-map
              ("TAB" . nil)
              ([tab] . nil)
              ("S-TAB" . my/shift-tab-dwim)
              ([backtab] . my/shift-tab-dwim))
  :config
  (require 'warnings)
  (add-to-list 'warning-suppress-types '(yasnippet backquote-change))
  (setq yas-prompt-functions '(yas-x-prompt yas-dropdown-prompt))
  (defun my/yas-shift-tab ()
    "Outdent code even inside snippets; retain other modes' previous field."
    (interactive)
    (if (derived-mode-p 'prog-mode)
        (my/outdent-current-line)
      (yas-prev-field)))
  (define-key yas-keymap (kbd "S-TAB") #'my/yas-shift-tab)
  (define-key yas-keymap [backtab] #'my/yas-shift-tab)
  (defun smarter-yas-expand-next-field ()
    "Expand a snippet or move to the next field if expansion fails."
    (interactive)
    (let ((old-point (point))
          (old-tick (buffer-chars-modified-tick)))
      (yas-expand)
      (when (and (eq old-point (point))
                 (eq old-tick (buffer-chars-modified-tick)))
        (ignore-errors (yas-next-field))))))

(provide 'init-completion)
;;; init-completion.el ends here
