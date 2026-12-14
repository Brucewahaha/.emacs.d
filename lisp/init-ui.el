;;; init-ui.el --- Fonts, themes and mode line -*- lexical-binding: t -*-
;;; Code:

;;; Font and frame preferences

(setq confirm-kill-emacs #'yes-or-no-p
      use-dialog-box nil)
(defcustom my/programming-font-families
  '("CaskaydiaMono Nerd Font Mono" "CaskaydiaMono NFM" "0xProto Nerd Font Mono" "Cascadia Mono" "JetBrains Mono"
    "Menlo" "Monaco" "Consolas" "Liberation Mono"
    "DejaVu Sans Mono" "monospace")
  "Preferred text fonts.  Use the selected font for Nerd icons if supported."
  :type '(repeat string)
  :group 'faces)
(defcustom my/cjk-font-families
  '("Maple Mono Normal NF CN"
    "Source Han Sans SC"
    "Microsoft YaHei"
    "Noto Sans SC"
    "PingFang SC")
  "Preferred CJK font families, ordered by preference."
  :type '(repeat string)
  :group 'faces)
(defcustom my/symbol-font-families
  '("Segoe UI Symbol" "Apple Symbols" "Noto Sans Symbols 2"
    "Noto Sans Symbols" "DejaVu Sans")
  "Preferred fonts for standard Unicode symbols."
  :type '(repeat string)
  :group 'faces)
(defcustom my/emoji-font-families
  '("Segoe UI Emoji" "Apple Color Emoji" "Noto Color Emoji"
    "Noto Emoji")
  "Preferred fonts for Emoji characters."
  :type '(repeat string)
  :group 'faces)
(defcustom my/ui-font-height 130
  "UI font height in 1/10 point."
  :type 'integer
  :group 'faces)
(defcustom my/buffer-font-height 140
  "Main Buffer text height in 1/10 point."
  :type 'integer
  :group 'faces)
(defcustom my/initial-frame-settings nil
  "Initial GUI frame parameters, such as width, height and fullscreen.
Applied once to each graphical frame after its fonts are configured."
  :type '(alist :key-type symbol :value-type sexp)
  :group 'frames)

(defun my/apply-initial-frame-settings ()
  "Apply machine-local sizing once to the selected graphical frame."
  (when (and (display-graphic-p)
             (not (frame-parameter nil 'my/initial-settings-applied)))
    (modify-frame-parameters nil my/initial-frame-settings)
    (set-frame-parameter nil 'my/initial-settings-applied t)))

(defun my/available-font (families)
  "Return the first installed member of FAMILIES on the selected frame.
Cache the font list per frame, not globally across daemon displays."
  (when (display-graphic-p)
    (let ((fonts (or (frame-parameter nil 'my/font-families)
                     (let ((fonts (font-family-list)))
                       (set-frame-parameter nil 'my/font-families fonts)
                       fonts))))
      (seq-find (lambda (family) (member family fonts)) families))))

(defun my/nerd-font-available-p ()
  "Return non-nil when this GUI frame can render Nerd Font icons."
  (frame-parameter nil 'my/icon-font))

;;; Line numbers, scrolling and visual feedback

(global-display-line-numbers-mode 1)
(setq display-line-numbers-type 'relative)
(column-number-mode t)
(setq use-short-answers t)
(setq visible-bell 1)
(setq scroll-margin 5
      maximum-scroll-margin 0.5
      scroll-conservatively 5)
(setopt show-paren-delay 0.05)

;; W32 rounds the frame to whole rows during theme font changes, including
;; while disabling the previous theme, before `enable-theme-functions' runs.
(when (and my/windows-p (listp frame-inhibit-implied-resize))
  (add-to-list 'frame-inhibit-implied-resize 'font))

(require 'init-tabs)

(defun my/setup-icons ()
  "Use the installed Nerd Font for icons, falling back to text if absent."
  (let ((family (my/nerd-font-available-p)))
    (when family
      (setq nerd-icons-font-family family))
    (setq doom-modeline-icon (and family (featurep 'nerd-icons))
          doom-modeline-major-mode-icon doom-modeline-icon
          doom-modeline-check-icon doom-modeline-icon
          doom-modeline-unicode-fallback nil)
    (force-mode-line-update t)))

(defun my/apply-ui-font-size ()
  "Apply `my/ui-font-height' to interface text faces."
  (dolist (face '(mode-line mode-line-active mode-line-inactive
                  header-line header-line-highlight
                  tab-line tab-line-tab tab-line-tab-current
                  tab-line-tab-inactive tab-bar tab-bar-tab
                  tab-bar-tab-inactive tooltip))
    (when (facep face)
      (set-face-attribute face nil :height my/ui-font-height))))

(defun my/setup-minibuffer-font-size ()
  "Use the UI font size for minibuffer input and completion text."
  (setq-local buffer-face-mode-face `(:height ,my/ui-font-height))
  (buffer-face-mode 1))

(add-hook 'minibuffer-setup-hook #'my/setup-minibuffer-font-size)

;;; Icons and mode line

(use-package nerd-icons
  :ensure t)
(use-package nerd-icons-dired
  :ensure t
  :hook (dired-mode . my/nerd-icons-dired-maybe-enable))
(defun my/nerd-icons-dired-maybe-enable ()
  "Enable Nerd Icons Dired when the selected frame supports its font."
  (when (my/nerd-font-available-p)
    (nerd-icons-dired-mode 1)))
(use-package doom-modeline
  :ensure t
  :init
  (setq doom-modeline-modal-icon nil)
  (doom-modeline-mode 1)
  :config
  (dolist (entry '((normal . "#8FCE8D")
                   (insert . "#86B7FF")
                   (visual . "#EFBA65")
                   (replace . "#FF8F91")
                   (motion . "#B6BDCA")
                   (emacs . "#B6BDCA")
                   (operator . "#B6BDCA")))
    (custom-set-faces
     `(,(intern (format "doom-modeline-evil-%s-state" (car entry)))
       ((t (:background ,(cdr entry) :foreground "#18282E" :weight bold)))))))


;;; Font selection and character coverage

(defun my/setup-font ()
  (interactive)
  (set-face-attribute 'default nil :height my/buffer-font-height)
  (let ((ef (my/available-font my/programming-font-families))
        (cf (my/available-font my/cjk-font-families))
        (symf (my/available-font my/symbol-font-families))
         (emjf (my/available-font my/emoji-font-families)))
    (when ef
      (set-face-attribute 'default nil :family ef))
    (when cf
      (set-fontset-font t 'han (font-spec :family cf))
      (set-fontset-font t 'cjk-misc (font-spec :family cf))
      (setf (alist-get cf face-font-rescale-alist nil nil #'equal) 0.9))
    ;; Org Modern uses standard Unicode symbols for bullets and checkboxes.
    (when symf
      (set-fontset-font t 'symbol (font-spec :family symf))
      (set-fontset-font t '(#x2000 . #x2bff) (font-spec :family symf))
      (when (facep 'org-modern-symbol)
        (set-face-attribute 'org-modern-symbol nil :family symf)))
    ;; Prefer the system emoji font over private-use icon fonts.
    (when emjf
      (set-fontset-font t '(#x1f000 . #x1faff) (font-spec :family emjf)))
    ;; Check the text font itself, not a fontset fallback, in both icon ranges.
    (let* ((spec (and ef (font-spec :family ef)))
           (entity (and spec (find-font spec)))
           (font (and entity (open-font entity)))
           (icons (and font (font-has-char-p font #xf418)
                       (font-has-char-p font #xf0026))))
      (set-frame-parameter nil 'my/icon-font (and icons ef))
      (when icons
        (set-fontset-font t '(#xe000 . #xf8ff) spec)
        (set-fontset-font t '(#xf0001 . #xf1af0) spec))
      (my/setup-icons))))

;;; Theme selection and overrides

(defcustom my/night-theme 'chyla-dark
  "Theme to load at startup and use as the night theme."
  :type 'symbol
  :group 'faces)

(defconst my/alternate-night-theme 'amaranth-dark)

(defcustom my/light-theme 'flatfluc
  "Light theme selected by `my/toggle-theme', not loaded at startup."
  :type 'symbol
  :group 'faces)

(defun my/after-enable-theme (theme)
  "Reapply font and tab adjustments after THEME is enabled.
Runs for every theme switch, including `M-x load-theme' and `consult-theme'."
  ;; `user' and `use-package' are settings pseudo-themes, not color themes.
  (unless (memq theme '(user use-package))
    ;; Store overrides in Chyla itself, not in the higher-priority user theme,
    ;; so disabling Chyla restores the next theme's own face definitions.
    (when (eq theme 'chyla-dark)
      (let ((custom--inhibit-theme-enable nil))
        (custom-theme-set-faces
         'chyla-dark
         '(default ((((type graphic)) (:background "#282c34" :foreground "#dddddd"))
                    (t (:background "#121212" :foreground "#dddddd"))))
         '(hl-line ((t (:background "#353b45"))))
         '(cursor ((t (:background "#FF9800"))))
          '(region ((t (:background "#3e4776")))))))
    (when (eq theme 'flatfluc)
      (let ((custom--inhibit-theme-enable nil))
        (custom-theme-set-faces
         'flatfluc
         '(default ((((type graphic)) (:background "#E5EAF0" :foreground "#425d78"))
                    (t (:background "#ecf0f1" :foreground "#425d78")))))))
    (when (eq theme 'amaranth-dark)
      (let ((custom--inhibit-theme-enable nil))
        (custom-theme-set-faces
         'amaranth-dark
         '(default ((((type graphic)) (:background "#282c34" :foreground "#e4e4ef"))
                    (t (:background "#000000" :foreground "#e4e4ef")))))))
    (my/setup-font)
    ;; Draw inside the glyph cell so a match never shifts adjacent text.
    (let ((color (or (face-background 'cursor nil t)
                     (face-foreground 'font-lock-keyword-face nil t)
                     (face-foreground 'default nil t))))
      (set-face-attribute 'show-paren-match nil
                          :inherit nil :background 'unspecified :foreground color
                          :weight 'unspecified :underline nil
                          :box `(:line-width (-2 . -2) :color ,color)))
    (my/apply-tab-faces)
    (my/apply-ui-font-size)))

(add-hook 'enable-theme-functions #'my/after-enable-theme)

(defun my/load-theme (theme)
  "Enable THEME after disabling every currently active theme."
  (dolist (enabled-theme (copy-sequence custom-enabled-themes))
    (disable-theme enabled-theme))
  (my/reset-tab-faces)
  (load-theme theme t))

(defun my/toggle-theme ()
  "Switch between the configured night and light themes."
  (interactive)
  (my/load-theme (if (and (not (memq my/light-theme custom-enabled-themes))
                          (or (memq my/night-theme custom-enabled-themes)
                              (memq my/alternate-night-theme custom-enabled-themes)))
                      my/light-theme
                    my/night-theme)))

(use-package chyla-dark-theme
  :ensure t
  :defer t)
(use-package amaranth-dark-theme
  :ensure t
  :defer t)
(use-package flatfluc-theme
  :ensure t
  :defer t)

(my/load-theme my/night-theme)
(global-set-key (kbd "C-c t t") #'my/toggle-theme)

(with-eval-after-load 'org-modern
  ;; `org-modern-symbol' is defined lazily when the first Org buffer is opened.
  (when (display-graphic-p)
    (my/setup-font)))

(defun my/setup-graphical-frame (&optional frame)
  "Configure fonts and icon state for graphical FRAME."
  (with-selected-frame (or frame (selected-frame))
    (when (display-graphic-p)
      (my/setup-font)
      (my/apply-ui-font-size)
      (my/apply-initial-frame-settings))))

(add-hook 'after-make-frame-functions #'my/setup-graphical-frame)
(add-hook 'window-setup-hook #'my/setup-graphical-frame)

(provide 'init-ui)
;;; init-ui.el ends here
