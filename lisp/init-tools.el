;;; init-tools.el --- Navigation, help, scrolling and Chinese input -*- lexical-binding: t -*-
;;; Code:

;;; Navigation and help

(use-package avy
  :ensure t
  :defer t
  :config
  (setq avy-timeout-seconds 0.3)
  (setq avy-all-windows t))

(use-package which-key
  :ensure nil
  :init
  (which-key-mode 1))
(use-package helpful
  :ensure t
  :bind (("C-h f" . helpful-function)
         ("C-h v" . helpful-variable)
         ("C-h k" . helpful-key)))

;;; Mouse support and scrolling

(use-package xt-mouse
  :ensure nil
  :config
  ;; Global mode also initializes terminals connected later by emacsclient.
  (xterm-mouse-mode 1))

(defun my/enable-pixel-scroll-on-graphical-frame (frame)
  "Enable precise pixel scrolling after a graphical FRAME is available."
  (with-selected-frame frame
    (when (display-graphic-p)
      (pixel-scroll-precision-mode 1))))

(add-hook 'after-make-frame-functions
          #'my/enable-pixel-scroll-on-graphical-frame)
(when (display-graphic-p)
  (pixel-scroll-precision-mode 1))

;;; Chinese input

(use-package pyim
  :ensure t
  :commands (pyim-convert-string-at-point pyim-activate)
  :init
  ;; C-\ toggles the default input method.
  (setq default-input-method "pyim")
  (setq pyim-default-scheme 'xiaohe-shuangpin)
  (setq pyim-page-tooltip 'posframe)
  ;; Keep ASCII punctuation while entering Chinese text.
  (setq-default pyim-punctuation-dict nil)
  :bind ("M-j" . pyim-convert-string-at-point))

(use-package pyim-basedict
  :ensure t
  :after pyim
  :config
  (pyim-basedict-enable))

(provide 'init-tools)
;;; init-tools.el ends here
