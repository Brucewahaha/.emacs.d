;;; local.example.el --- Machine-local configuration example -*- lexical-binding: t -*-

;; 使用方法：
;; 1. 首次使用可复制为 local.el；已有 local.el 时，只复制需要的片段。
;; 2. 在 local.el 中去掉示例代码前的「;; 」，多行表达式需完整取消注释。
;; 3. 重启 Emacs（包括 daemon），用 M-x my/check-local-environment 检查环境。
;; local.el 在各模块之前加载，Git 不同步。保留注释即可沿用共享配置。
;; 用 C-s 搜索章节标题，如「光标颜色」或「Vertico」。

;;; 1. 字体与字号

;; GUI 字号单位是 0.1 pt，例如 135 表示 13.5 pt。终端字体由终端设置。
;; 正文（默认 14 pt）：
;; (setq my/buffer-font-height 140)
;; 状态栏、两层标签栏、Header Line、minibuffer 和提示框（默认 13 pt）：
;; (setq my/ui-font-height 130)

;; 每个列表独立替换对应的默认值，按顺序选用第一个已安装的字体。
;; 正文和图标共用字体；正文缺少 Nerd Font 图标时，状态栏回退到文字。
;; (setq my/programming-font-families
;;       '("CaskaydiaMono Nerd Font Mono" "CaskaydiaMono NFM"
;;         "0xProto Nerd Font Mono" "monospace"))
;; (setq my/cjk-font-families '("Maple Mono Normal NF CN" "Noto Sans SC" "Microsoft YaHei"))
;; (setq my/symbol-font-families '("Noto Sans Symbols 2" "Segoe UI Symbol" "DejaVu Sans"))
;; (setq my/emoji-font-families '("Noto Color Emoji" "Segoe UI Emoji"))

;;; 2. 主题与光标颜色

;; 启动时使用深色主题，C-c t t 切换深浅。默认 chyla-dark / flatfluc。
;; 请先确认所选主题已安装，可用 M-x load-theme 查看。
;; (setq my/night-theme 'amaranth-dark
;;       my/light-theme 'flatfluc)

;; GUI 光标和匹配括号默认跟随主题。要自定义颜色，下面两种方案只选一种。
;; 深色背景可试：
;;   #FFFFFF 纯白     #E8E8E8 亮白灰   #D9D9D9 经典白灰（选中标签底色）
;;   #C0C0C0 银灰     #B0B0B0 中浅灰   #D8DEE9 冷白灰   #E0DDD8 暖白灰
;; A. 所有 GUI 主题固定使用同一种颜色：
;; (custom-set-faces '(cursor ((((type graphic)) (:background "#D9D9D9")))))
;; B. 经常切换深浅主题时，按背景分别指定颜色：
;; (custom-set-faces
;;  '(cursor ((((type graphic) (background dark))  (:background "#D9D9D9"))
;;            (((type graphic) (background light)) (:background "#303030")))))

;;; 3. Evil 光标形状与闪烁

;; default：Normal 方块，Insert 竖线，均闪 10 次。
;; block：Normal 常亮方块，Insert 持续闪烁的方块。
;; (setq my/cursor-style 'block)
;; 单项设置优先于预设。nil 常亮，0 持续闪烁，正整数指定闪烁次数。
;; TTY 不支持有限次数，正整数按常亮处理。Insert 形状可选 box 或 bar。
;; (setq my/normal-cursor-blinks nil
;;       my/insert-cursor-shape 'bar
;;       my/insert-cursor-blinks 5)

;;; 4. Evil Leader 与快捷键

;; 仅在 Normal 状态使用。绑定列表整体替换默认值，保留 f 可继续按行全选。
;; 示例：f 重放按键序列，w s 直接调用保存命令。
;; (setq my/evil-leader-key "SPC")
;; (setq my/evil-leader-bindings `(("f" . ,(kbd "g g V G"))
;;                                ("w s" . save-buffer)))

;;; 5. Minibuffer 候选预选（Vertico）

;; directory（默认）：文件补全停在目录路径时选中输入行，其他情况通常选第一项。
;; prompt：优先选中自己输入的内容，用 C-n 进入候选列表，C-p 返回上一项。
;; 例如新建文件时，输入部分文件名后按 RET 可直接使用输入的名字。
;; 要求精确匹配的命令（如 M-x）仍需有效候选。此项不影响编辑区 Corfu。
;; (setq vertico-preselect 'prompt)

;;; 6. GUI 窗口初始尺寸

;; 每个新 Frame（包括 daemon 客户端）只应用一次。以下两种方式只选一种。
;; A. 按字符列数和文本行数设置，不是像素：
;; (setq my/initial-frame-settings '((width . 120) (height . 40)))
;; B. 启动时最大化，不是系统全屏：
;; (setq my/initial-frame-settings '((fullscreen . maximized)))

;;; 7. 软件包源

;; 清华镜像不可用时可切换到官方源。
;; (setq my/package-archives-override
;;       '(("gnu" . "https://elpa.gnu.org/packages/")
;;         ("nongnu" . "https://elpa.nongnu.org/nongnu/")
;;         ("melpa" . "https://melpa.org/packages/")))

;;; 8. Org 工作目录

;; 指向本机同步目录。默认 Windows 为 %USERPROFILE%/org，其他平台为 ~/org。
;; (setq my/org-directory "D:/Documents/org")

;;; 9. 外部工具与终端

;; 补充工具所在目录（例如 LLVM、Git、Node），不是可执行文件的完整路径。
;; (setq my/extra-exec-paths
;;       (cond
;;        ((eq system-type 'darwin)
;;         '("/opt/homebrew/bin" "/opt/homebrew/opt/llvm/bin"))
;;        ((eq system-type 'windows-nt)
;;         '("C:/Program Files/LLVM/bin"))
;;        (t
;;         '("~/.local/bin"))))

;; Linux、WSL 和 macOS 上的 Eat 使用此 Shell；原生 Windows 使用 Eshell。
;; (setq my/preferred-shell "/bin/zsh")

;;; 10. Windows 桌面通知

;; 已安装 PowerShell 的 BurntToast 模块时，可用它发送通知。
;; (setq my/notification-function
;;       (lambda (title body)
;;         (when (executable-find "powershell.exe")
;;           (start-process
;;            "emacs-notification" nil "powershell.exe" "-NoProfile" "-Command"
;;            (format "New-BurntToastNotification -Text %S, %S" title body))
;;           t)))

;;; local.example.el ends here
