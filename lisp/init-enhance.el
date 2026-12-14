;;; init-enhance.el --- Dashboard, minibuffer completion and search -*- lexical-binding: t -*-
;;; Code:

(defun my/consult-ripgrep-dwim ()
  "Search with Ripgrep, initially using the region or symbol at point."
  (interactive)
  (consult-ripgrep
   nil
   (if (use-region-p)
       (buffer-substring-no-properties (region-beginning) (region-end))
     (thing-at-point 'symbol t))))

;;; File history and automatic refresh

(use-package emacs
  :init
  (recentf-mode 1)
  (save-place-mode 1)
  (global-auto-revert-mode 1)
  (setq history-length 25
        auto-revert-interval (if my/windows-p 5 2)
        ;; Preserve external clipboard text before a kill replaces it.
        save-interprogram-paste-before-kill t
        kill-do-not-save-duplicates t))

(global-set-key (kbd "<f5>") #'revert-buffer)

(defun my/use-polling-for-synced-org-file ()
  "Use polling for Org files replaced by Windows sync clients."
  (when (and my/windows-p
             buffer-file-name
             (file-in-directory-p buffer-file-name org-directory))
    (setq-local auto-revert-use-notify nil)))

(add-hook 'org-mode-hook #'my/use-polling-for-synced-org-file)

;;; Dashboard and highlighting

(use-package dashboard
  :ensure t
  :config
   (defun my/dashboard-goto-first-item ()
     "Place point on the first Dashboard item after initialization."
     (goto-char (point-min))
     (widget-forward 1))
   (setq dashboard-banner-logo-title "Welcome to Emacs!")
   (setq dashboard-startup-banner 'logo)
   (setq dashboard-projects-backend 'project-el)
   (setq dashboard-projects-switch-function #'dired)
   (setq dashboard-page-separator "\n────────────────────────────────────────\n")
   (setq dashboard-icon-type 'nerd-icons
         dashboard-display-icons-p #'my/nerd-font-available-p
         dashboard-set-file-icons t)
   (setq dashboard-items '((bookmarks . 10)
                             (recents . 10)
                             (projects . 6)))
   (add-hook 'dashboard-after-initialize-hook #'my/dashboard-goto-first-item)
   (dashboard-setup-startup-hook))

;; Built-in highlighting; M-s h u removes a highlight.
(global-set-key (kbd "<f3>") #'highlight-symbol-at-point)

;; C-c t r toggles rainbow delimiters across programming buffers.
(defvar my/rainbow-delimiters-enabled nil
  "Non-nil enables rainbow delimiters in programming buffers.")

(defun my/rainbow-delimiters-maybe-enable ()
  "Enable rainbow delimiters in this buffer when enabled globally."
  (when my/rainbow-delimiters-enabled
    (rainbow-delimiters-mode 1)))

(defun my/toggle-rainbow-delimiters ()
  "Toggle rainbow delimiters in all programming buffers."
  (interactive)
  (setq my/rainbow-delimiters-enabled (not my/rainbow-delimiters-enabled))
  (dolist (buffer (buffer-list))
    (with-current-buffer buffer
      (when (derived-mode-p 'prog-mode)
        (rainbow-delimiters-mode
         (if my/rainbow-delimiters-enabled 1 -1)))))
  (message "彩虹括号已%s" (if my/rainbow-delimiters-enabled "开启" "关闭")))

;; The hook is ours, so the package itself loads only when first enabled.
(add-hook 'prog-mode-hook #'my/rainbow-delimiters-maybe-enable)
(global-set-key (kbd "C-c t r") #'my/toggle-rainbow-delimiters)

(use-package rainbow-delimiters
  :ensure t
  :commands rainbow-delimiters-mode)

;;; Minibuffer completion and search

(use-package vertico
  :ensure t
  :init
  (vertico-mode 1)
  :config
  (setq vertico-cycle t))


;; Keep path completion compatible with partial directory names.
(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :ensure t
  :init
  (marginalia-mode 1))

(use-package savehist
  :init
  (savehist-mode 1))

(use-package consult
  :ensure t
  :bind (("C-s" . consult-line)
         ("M-y" . consult-yank-pop)
         ("C-x b" . consult-buffer)
         ("C-c r" . consult-recent-file)
         ("M-g i" . consult-imenu)
         ("M-g g" . consult-goto-line)
         ;; Extend the built-in M-s prefix instead of replacing it.
         :map search-map
         ("r" . my/consult-ripgrep-dwim)
         ("g" . consult-git-grep))
  :hook (completion-list-mode . consult-preview-at-point-mode))

;;; Candidate actions and editable search results

(use-package embark
  :ensure t
  :bind (("C-." . embark-act)
         ("M-." . embark-dwim)
         ("C-h B" . embark-bindings))
  :init
  (setq prefix-help-command #'embark-prefix-help-command))

(use-package embark-consult
  :ensure t
  :after (embark consult)
  :demand t)

;; Wgrep's autoloads enable editing in grep results on demand.
(use-package wgrep
  :ensure t
  :defer t
  :custom
  (wgrep-auto-save-buffer t))

(provide 'init-enhance)
;;; init-enhance.el ends here
