# 操作手册

[返回 README](README.md) · [本机配置示例](local.example.el) · [本机配置](#本机配置) · [主题与图标](#主题与图标)

面向本仓库的日常操作、快捷键和维护。配置概览与安装入口见 [README](README.md)。

## 导航

- [首页与书签](#首页与书签)
- [编辑与补全](#编辑与补全)
- [标签、窗口与退出](#标签窗口与退出)
- [终端、弹窗与文件树](#终端弹窗与文件树)
- [项目编译](#项目编译)
- [搜索、文件与帮助](#搜索文件与帮助)
  - [Vertico 输入与预选](#vertico-输入与预选)
  - [PDF 阅读](#pdf-阅读)
- [补全、诊断与跳转](#补全诊断与跳转)
- [项目、Git 与文件管理](#项目git-与文件管理)
- [Dired 常用操作](#dired-常用操作)
- [批量编辑](#批量编辑)
- [Org 工作流](#org-工作流)
- [环境与维护](#环境与维护)

## 阅读约定

```text
C- / M- / S-       Ctrl / Alt（Meta）/ Shift
C-c p f            先按 Ctrl+c，再按 p，再按 f
gd / g d           依次按 g、d，不是同时按住
M-x 命令名         按 Alt+x，输入命令名称并确认
```

- **Buffer**：缓冲区，同一 Buffer 可以在多个窗口显示。
- **Window / Frame**：Emacs 内部分屏／整个 Emacs 窗口。

> Vim 按键默认用于 Evil 普通状态。插入、补全、Dired、Org 等场景的专用按键会单独注明。

<details>
<summary>组件速查与配置入口</summary>

| 功能 | 组件 | 用途 |
| --- | --- | --- |
| Vim 编辑 | Evil、Evil Collection | 普通/插入/可视状态，以及各模式的 Vim 按键 |
| 批量编辑 | Evil Multiedit、Evil Surround、Move Text | 同步编辑匹配项、操作包围符、移动代码行 |
| 搜索与选择 | Vertico、Orderless、Consult、Marginalia | 垂直候选、多关键词匹配、搜索及候选说明 |
| 候选操作 | Embark、Wgrep | 对候选执行操作、编辑搜索结果 |
| 代码补全 | Corfu、Cape、Yasnippet | 补全弹窗、文件/文本/关键词候选、代码模板 |
| 开发工具（内置） | Eglot、Flymake、Project、Compilation | LSP、诊断、项目管理与编译 |
| Git | Magit | 查看差异、暂存、提交等 Git 操作 |
| 缩进与显示 | EditorConfig、Tree-sitter、Whitespace、Indent Bars、Rainbow Delimiters | 项目缩进规则、语法分析、异常空白提示、作用域竖线和彩虹括号 |
| 窗口与撤销 | Tab Line、Tab Bar、Winner（内置）、Popper、Ace Window、Vundo | 标签、布局恢复、临时窗口、窗口选择、撤销历史 |
| 文件管理 | Dired（内置）、Dired Subtree、Treemacs | 目录操作、展开子目录、项目侧栏 |
| 终端与远程 | Eat、Eshell / TRAMP（内置）、tramp-rpc | 内置终端及 SSH 远程开发 |
| 中文输入 | Pyim、Pyim Basedict | 小鹤双拼及基础词库 |
| Org | Org / Agenda（内置）、Org Modern、Calfw、Cal China X | 任务捕获、日程、外观和日历 |
| Lisp / Scheme | Paredit、Geiser Racket | 结构化编辑、Scheme REPL 与 SICP |
| 界面与帮助 | Chyla / Amaranth / Flatfluc、Doom Modeline、Nerd Icons、Dashboard、Which Key、Helpful、Avy | 主题、状态栏、图标、首页、按键提示、帮助与跳转 |
| 大文件保护（内置） | So Long | 对大文件和超长行关闭重型增强 |
| 可选环境工具 | Exec Path from Shell、Envrc、GCMH | 已安装时导入 Shell 环境、支持 direnv、管理垃圾回收 |

配置入口是 [init.el](init.el)，功能模块位于 [lisp/](lisp/)。搜索相关配置看 `init-enhance.el`，编辑看 `init-editing.el`，LSP 看 `init-lsp.el`，Org 看 `init-org.el`。

</details>

## 首页与书签

Dashboard 按以下顺序显示：

| 区块 | 显示上限 | 操作 |
| --- | --- | --- |
| Bookmarks | 10 | 打开固定的文件、目录或位置 |
| Recent Files | 10 | 打开最近访问过的文件 |
| Projects | 6 | 在当前窗口打开项目根目录的 Dired |

当前 Dashboard 版本的列表长度需要数字，因此书签区使用 10 项上限；书签总数不限。
首页只列出已有记录，没有足够记录时不会补满列表。

### 添加、更新和删除书签

```text
C-x r m                 在文件位置或 Dired 目录中添加书签，输入名称
C-x r b                 选择书签并跳转
C-x r l                 查看全部书签，不受首页显示上限影响
M-x bookmark-delete     按名称删除一个书签
M-x bookmark-save       立即保存书签
M-x dashboard-open      刷新首页
```

更新位置：在新位置再次 `C-x r m`，使用同一名称。

书签列表（`C-x r l`）的 Evil 普通状态中：

```text
d / x / u          标记删除 / 执行删除 / 取消标记
r                  重命名
```

> 删除书签只删除入口，不删除源文件。书签默认在正常退出时保存。

启动时不恢复上次的分屏和 Buffer 布局。最近文件、输入历史和文件上次编辑位置仍会保留。

## 编辑与补全

以下 Enter/Tab 行为用于编程 Buffer 的 Evil **插入状态**；不替代 Org、Dired 等模式的专用按键。

```text
RET                按语法缩进新行，括号间换行由语言模式和 Electric Pair 处理
TAB                有 Corfu 菜单时确认；否则插入一级空白，不主动补全
C-M-\              按语言语法整理选区缩进
S-TAB              代码行退一级行首缩进，最少到零；LaTeX/Org 保留模板操作
C-/                注释/取消注释当前整行或选区触及的完整行
s                  输入两个字符，用 Avy 跳转；普通/可视状态
M-↑ / M-↓          移动代码行或选区；Lisp 插入状态保留 Paredit 按键
C-c t c            开关 Corfu 补全弹窗，不影响 LSP
C-c t r            开关彩虹括号，默认关闭
C-c t t            切换深色/浅色主题
F3 / M-s h u       高亮当前符号/取消高亮
```

### 缩进与输入规则

- 优先级：项目 `.editorconfig` / 局部变量 → 检测已有文件缩进 → 默认 4 格。
- 通常使用空格；Makefile / Go 等保留语言自己的 Tab 规则。
- C/C++ 默认 BSD / Allman 风格，输入 `:`、`;` 不重新缩进当前行。
- C++ 的 `case` 和 `default` 在 `switch` 内缩进一级。
- Python 的 `Tab` / `Shift+Tab` 按 `python-indent-offset` 进退一级，默认 4 格；文件里已有的 Tab 字符仍按 Python 的 8 列制表位显示。
- Corfu 菜单打开时，代码中的 `S-TAB` 仍退缩进；候选用 `C-n/C-p` 选择。
- 输入 2 个字符后等待约 0.2 秒自动补全；Cape 文本候选只扫描当前 Buffer。
- 代码模板：`M-x yas-expand` 展开，或 `C-c & C-s` 选择插入。

> 保存时不自动格式化，也不自动清理空白。手动格式化使用 `C-c l f`。

### 显示与 Lisp 编辑

- 普通空格不显示圆点，不专门标记行尾空白；保留 Tab 和特定混用提示。
- 缩进竖线高亮当前语法作用域；在行首空白处也按本行语句判断作用域。
- 通常由 Electric Pair 自动配对括号，Lisp / Scheme 由 Paredit 管理，minibuffer 不自动配对。
- 匹配括号在空闲 0.05 秒后高亮。GUI 中括号和 2 px 矩形内框使用光标色，保留原背景；没有光标色时依次回退到关键字色和正文色。
- 上下移动时尽量在光标与窗口上下边缘之间保留 5 行，文件首尾和很矮的分屏除外。
- Lisp 中保留 `M-s` 搜索前缀；`C-c s` 去掉当前表达式外层结构、保留内容。

主题及字体的具体设置见[环境与维护](#环境与维护)。

## 标签、窗口与退出

以下 Vim 按键用于 Evil 普通状态；`[b` / `]b`、数字标签跳转也支持 Motion 状态。

### 标签与退出

分屏内的 `tab-line` 切换 Buffer；顶部 `tab-bar` 切换整套分屏布局。两个 `×` 分别关闭所在层的标签。

```text
[b / ]b             按当前窗口的标签顺序切换 Buffer
Ctrl+Tab / Ctrl+Shift+Tab  切到当前窗口同组的下一个／上一个标签
Ctrl+=              在当前窗口最近使用的两个 Buffer 间来回切换，可跨组
Ctrl+Shift+1..9      跳到第 1–9 个标签，需要系统和终端支持
C-x t 2 / C-x t r    新建布局标签／重命名当前布局
C-x t o / C-x t 0    切换到下一个布局／关闭当前布局
:q / ZQ / 标签 ×    关闭当前窗口的标签，保留分屏
:wq / :x / ZZ       保存并关闭标签；:x / ZZ 仅在修改后保存
:qa / :wqa          退出 Emacs/保存后退出
q                   退出临时窗口；Capture 中取消；普通编辑区仍用于录制宏
```

### 分屏与窗口选择

```text
C-w v / C-w s      向右/向下分屏
C-w h/j/k/l        在窗口间移动
C-w x              与下一个窗口交换状态，包括窗口内标签
C-w r / C-w R      按循环顺序轮转窗口内容/反向轮转
C-w u / C-w C-r    撤销/重做布局
C-w o / M-o        用 Ace Window 选择窗口，不是只保留当前窗口
C-w m              搬运当前 Buffer 到另一个普通窗口
C-w q / C-w C-q    删除分屏、保留 Buffer；不能删除时提示，不退出 Emacs
C-w c / C-x 0      删除分屏、保留 Buffer；也可隐藏终端面板
```

### 标签的关闭规则

1. 其他窗口或 Frame 仍有同一 Buffer 的标签，即使未选中，也只从当前窗口移出。
2. 所有窗口中的最后一份标签关闭时，才尝试 kill Buffer；未保存修改需确认。
3. `:q!` 只在实际 kill 时丢弃修改，不丢弃其他窗口共享的编辑。
4. `C-x k` 明确尝试全局关闭 Buffer；不等于仅移除当前标签。

> 关闭标签不会删除分屏。临时窗口中的 `q` 使用 `quit-window`，可能删除临时分屏，也可能恢复之前的 Buffer。

### 搬运、交换与标签显示

- `C-w m`：选择目标窗口，移除源标签，保留源分屏；目标旧 Buffer 留作标签，焦点跟随。
- 只有一个可用目标时直接搬运；不支持 Popup、侧边或专用窗口。
- `C-u M-o`：交换两个窗口正在显示的 Buffer，不是搬运标签。
- Ace Window 提示字母使用 3 倍相对字号；TTY 字号仍受终端控制。
- 每个窗口分别保留标签序列，普通 Buffer、Dired 和 `*特殊 Buffer*` 各自分组；用 `C-x b` 可跨组按名称切换。
- 当前标签为浅灰底黑字，无外框；鼠标左键可在同一窗口内拖动排序。
- 顶部 `tab-bar` 使用同样的编号、`|` 分隔和配色。仅当两层标签栏同时显示时，才用编辑区背景色在上下两排之间留出空隙。单独显示 `tab-line` 时不加上划线。
- 两层标签栏和未选中标签使用编辑区背景色。GUI 下悬停时，蓝灰色背景覆盖整个未选中标签，关闭按钮单独凸起。Emacs 31 的布局标签使用原生文字悬停接口。
- Dired 标签以 `/` 结尾；上下级目录导航沿用原槽位，已有目标标签则保留其位置。

`C-x 3` / `C-w v` 新分屏初始显示当前 Buffer，只带该 Buffer 的标签；原窗口仍保留它。
当前配置不自动切换焦点，可用 `C-w l` 进入右侧。

## 终端、弹窗与文件树

```text
C-`                首次打开终端；之后在终端和原编辑窗口之间切换焦点
C-w t              切换终端面板在右侧/底部；普通状态，仅 GUI
C-c `              显示/隐藏最近的 Popper 弹窗
M-`                循环切换 Popper 弹窗
C-M-`              切换当前 Buffer 是否由 Popper 管理
C-e                编辑区与 Treemacs 间切换；未打开时显示当前项目，普通状态
```

### 终端面板

- GUI 默认在右侧，TTY 默认在底部。
- Linux、WSL、macOS 使用 Eat；原生 Windows 使用 Eshell。
- 复用同一终端 Buffer，不按项目或主机自动创建。
- 终端快捷键只负责打开和切换焦点；隐藏面板用 `C-w q` 或 `C-x 0`。

在终端的输入状态中，先按 `Esc` 回到 Evil 普通状态，再执行窗口命令。
Eat 中若曾用 `C-c C-z` 将 Esc 转发给终端程序，先用同一按键切回，再按 Esc。

### Treemacs 内的按键

```text
h                  根目录上移
l                  将目录设为根，或打开文件
H                  显示/隐藏隐藏文件
a / r / c / d      新建/重命名/复制/删除
\                  关闭侧栏
```

## 项目编译

```text
C-c b c            保存修改，确认并运行当前 Buffer 的编译命令
C-c b r            保存修改，重复上次编译；没有记录时询问命令
M-x compile        无历史或局部设置时命令为空，自行输入 Shell 命令
RET                在编译错误处访问对应文件和行
M-g n / M-g p      从代码或输出访问下一/上一处错误，可跨文件
M-n / M-p          在编译输出中仅移动到下一/上一条错误信息
```

> **保存范围**：`C-c b c/r` 通过 `save-some-buffers t` 将已修改的文件 Buffer 写回原文件，不限于当前项目。
> 默认不处理 Scratch 等非文件 Buffer。这不是写入自动保存恢复副本；权限或写入错误仍可能导致保存失败。

### 错误跳转时的窗口选择

编译输出由 Popper 放在底部，默认约占 1/3 高度。

1. 目标文件已在当前 Frame 的编辑窗口显示：复用那个窗口。
2. 尚未显示：在最近使用的普通编辑窗口中打开，旧文件保留为标签。
3. 已有 Buffer 会复用；终端、文件树、侧边和弹窗不作为目标。
4. 只有没有可用编辑窗口时才尝试新建分屏，编译输出保留。

`M-g n/p` 也能导航 grep / occur 结果，无需切回输出窗口。
来源混淆时用 `M-x next-error-select-buffer` 指定结果 Buffer；修改代码后需重新编译，输出才会更新。

默认编译命令按以下顺序选择，提示时都可以修改，修改后该 Buffer 会记住：

1. `.dir-locals.el` 或文件局部变量里的 `compile-command`，例如项目根放 `((nil . ((compile-command . "ninja -C build"))))`。
2. 项目根的构建文件：`CMakeLists.txt`、`Makefile`、`Cargo.toml`、`go.mod`，在项目根运行。
3. 文件所在目录的同类构建文件，在该目录运行。
4. 单文件：C/C++/Rust 编译并运行同名程序，Go 用 `go run`，Python、Shell 直接执行，在文件所在目录运行。

## 搜索、文件与帮助

```text
C-x C-f / C-x C-s  打开/保存文件
F5                 从磁盘重新读取文件
C-x b / C-x k      搜索切换/选择全局关闭 Buffer
C-SPC              设置标记，再移动光标选择区域；插入状态
C-c r              打开最近文件
M-y                搜索复制/剪切历史，选择粘贴
C-. / M-.          Embark 候选操作/上下文默认操作
C-h f / C-h v      函数/变量帮助
C-h k / C-h B      按键帮助/当前可用按键
C-h w / C-h b      查询命令的快捷键/列出当前绑定
M-g g              跳到行号
C-\ / M-j          切换小鹤双拼/转换光标前的拼音
```

### Vertico 输入与预选

`M-x`、`C-x C-f` 等命令在窗口底部的 minibuffer 读取输入。Vertico 的第一行是你自己输入的内容（prompt），下面是候选列表。`C-n` / `C-p` 移动选择，`RET` 确认，`C-g` 取消。

| `vertico-preselect` | 初始选择 |
| --- | --- |
| `directory`（默认） | 文件补全停在已有目录路径时选中输入行；其他情况通常选中第一个候选。 |
| `prompt` | 优先选中输入行；要选第一个候选时按 `C-n`。 |

例如目录里已有 `main.cpp`，你想新建 `main.c`。若 `main.cpp` 已被预选，按 `M-RET` 可直接提交输入的 `main.c`。如果经常这样操作，可在 `local.el` 中设置：

```elisp
(setq vertico-preselect 'prompt)
```

恢复默认可删除这行后重启，或把 `prompt` 改为 `directory`。预选不改变命令本身的匹配要求，如 `M-x` 仍需有效命令名。Org Capture 的标签输入单独使用 `prompt`；编辑区的 Corfu 不受此设置影响。

### PDF 阅读

用 `C-x C-f` 打开 PDF。图形界面的内置 DocView 需要 Ghostscript 或 MuPDF 渲染页面。以下是 Evil Collection 在 `doc-view-mode` 普通状态下的按键：

```text
j / k              向下／向上逐行滚动
h / l              横向滚动（页面比窗口宽时）
SPC / DEL          向下／向上滚动一屏（DEL 即退格键）
gj / gk            下一页／上一页，也可用 C-j / C-k
gg / G / J         首页／末页／指定页码
+ / - / 0          放大／缩小／恢复缩放
W / H / P          适应窗口宽度／高度／整页
C-c C-t            打开提取后的文本，便于用 Evil 选择和复制
q                  退出阅读窗口
```

- 默认在页边界停下，按 `gj` / `gk` 翻页。临时启用跨页滚动：`M-:` 输入 `(setq-local doc-view-continuous t)` 后回车。
- DocView 显示的是页面图像，不能直接用 `v` 逐字选择。`C-c C-t` 和 PDF 文本搜索需要 `pdftotext`；纯扫描件需要先有 OCR 文本层。

### 搜索怎么选

```text
C-s                搜当前 Buffer 正文，包含未保存修改
M-s r              搜项目/目录的磁盘正文，包含注释和字符串
M-s s              搜 Eglot 服务器已知的工作区符号，如函数、类、变量
M-g i              找当前 Buffer 的函数/章节（Imenu）
C-c p f            搜项目文件名
C-x b              找已打开的 Buffer 等候选，可浏览预览
```

- 多数补全界面可用空格分隔筛选词，例如 `M-x` 输入 `buffer kill`。
- `M-s s` 需要服务器支持 `workspace/symbol`；不是查任意正文，也不是查全部调用位置。
- 只记得正文、不记得 Buffer 名时，可用 `M-x consult-line-multi` 搜索已打开的项目 Buffer。
  加 `C-u` 则搜索所有 Buffer。

> **F5 会重新读盘**：未修改的 Buffer 通常也会自动刷新；有未保存修改时，确认重读会丢弃它们。

### Ripgrep 输入方式

提示括号中的路径是搜索根：默认项目根，未识别项目则用当前目录。
它不是全盘搜索，通常遵循 `.gitignore` 并跳过隐藏文件。

指定目录用 `C-u M-x consult-ripgrep RET`；当前包装后的 `C-u M-s r` 不支持这个入口。

- `#timeout`：搜索 `timeout`，`#` 是分隔符，不是搜索词。
- `#timeout#client.cpp`：先搜索 `timeout`，再按路径/内容筛选返回结果中的 `client.cpp`。
- 它与 grep 都搜索文件内容，主要区别是 Consult 提供实时候选和预览；传统 `grep/rgrep` 直接保留结果 Buffer。

### 按键帮助、剪贴板与原生搜索

- 在实际 Buffer 和 Evil 状态中用 `C-h k` 查键；按前缀后停顿可看 Which Key。
- `M-y` 可以选择历史粘贴内容，也可在粘贴后更换刚才的内容。
- Emacs 覆盖外部剪贴板前会先保留其内容，跳过连续重复项；kill ring 不跨会话保存。
- 原生 Isearch：`M-x isearch-forward`，搜索中 `C-s/C-r` 前后查找，`RET` 结束。
- `M-.` 是 Embark 默认操作，不是定义跳转；代码导航用 `gd/gr`。

### Wgrep 批量修改

1. `M-s r` 搜索，再用 `C-. E`（`embark-export`）导出 grep 结果。
2. `M-x wgrep-change-to-wgrep-mode`，编辑结果正文。
3. `C-c C-c` 应用，或 `C-c C-k` 取消未应用修改；结果中的 `RET` 可访问源位置。

> **Wgrep 会自动保存修改到的源文件。** 应用后检查 Git diff；变量改名优先用 `C-c l r`，避免误改同名文字。

## 补全、诊断与跳转

以下导航和文档键用于 **Eglot 管理的代码 Buffer 的 Evil 普通状态**；补全键用于插入状态。
LSP 功能需要对应语言服务器。Dired、Org 等专用模式可能覆盖同名按键，不应直接套用此处说明。

```text
C-M-i              手动触发补全，Ctrl+Alt+i；插入状态
C-n / C-p          补全菜单中的下一/上一候选
TAB / M-RET        确认补全；RET 仍换行
gd / gr            找定义/找引用
gD                 在其他窗口找定义
C-t / M-,          返回定义跳转前的位置/Xref 历史后退
C-M-,              Xref 历史前进
g h                eldoc-box 浮窗文档，适合 GUI；C-g 隐藏
K                  打开 Eldoc 已收集文档的独立 Buffer
C-c l r            重命名符号
C-c l a / C-c l f  Code Action/手动格式化 Buffer
M-n / M-p          代码中的下一/上一 Flymake 实时诊断
```

### 文档与导航的边界

- Eglot 经由 Xref 调用语言服务器；`gd/gr` 是语义导航，`M-s r` 是文本搜索。
- C/C++ 的结果依赖 clangd 的编译参数和索引；复杂项目建议提供 `compile_commands.json`。
- `gi` 仍是回到上次插入位置并进入 Insert，不是找实现。
- 光标放在符号或参数附近稍作停顿，底部 Eldoc 会显示可用的签名、类型或说明。
- `K` 的最终绑定来自 Evil Collection；没有文档时先用 `M-x eldoc` 请求，再等待结果。
- 在 TTY 中优先使用底部 Eldoc 或 `K`，不要依赖 GUI 子窗口式的 `g h`。

`C-SPC` 仍用于设置标记。手动补全选用 Ctrl+Alt+i，避免 Alt+Tab 与系统窗口切换冲突。
Corfu 当前只用于编辑区，不在 minibuffer 中自动弹出；也没有启用“转移到底部”的额外命令。

### 行内提示与着色

- C/C++ 参数名、类型等行内提示默认关闭。
- Eglot 语义着色默认关闭，保留语言模式／Tree-sitter 高亮。

```text
M-x eglot-inlay-hints-mode       在当前 Buffer 手动开关行内提示
M-x eglot-semantic-tokens-mode   在支持的 Eglot 版本中开关语义着色
```

这些设置不影响补全、导航、重命名和诊断。重新进入 Eglot 管理状态时重新应用默认规则。

## 项目、Git 与文件管理

```text
C-c p p            切换项目
C-c p f / C-c p b  查找项目文件/切换项目 Buffer
C-c p D / C-c p e  在项目根打开 Dired/Eshell
C-x g              Magit Status
M-g n / M-g p      下一/上一处编译错误
M-!                在当前目录执行 Shell 命令
C-x d / C-x C-j    打开 Dired/定位当前文件所在目录
```

项目默认主要按 Git 等版本控制识别；只有 C++ 文件或 `CMakeLists.txt` 不保证被识别。
`C-c p f` 先询问目录通常表示未识别项目，可以临时选择普通目录。

> 编译命令的构建文件检测，与 Project 的项目识别是两套逻辑。

在目标文件/Dired 中按 `M-:` 执行下式，返回项目根或 `nil`；`M-: default-directory` 查看当前 Buffer 的目录：

```elisp
(when-let ((project (project-current nil)))
  (project-root project))
```

## Dired 常用操作

以下用于 Evil Collection 的 Dired 普通状态。大写按键需要 Shift；有标记时批量处理标记项，
没有标记时通常处理光标所在项。复制、移动时，另一个 Dired 窗口可作为默认目标目录。

```text
RET / g f          打开文件或目录
- / ^              上一级目录
j / k              下一/上一行
TAB                展开/收起子目录；启用图标时自动补上图标
m / u / U          标记/取消当前标记/取消全部
t / % m            反转标记/按文件名正则批量标记
C / R              复制/重命名或移动，可批量作用于标记项
D                  删除当前文件或标记项，需要确认
d / x              标记待删除/执行删除
+                  新建目录
g r / o            刷新/切换名称与修改时间排序
(                  隐藏/显示权限、大小等详情
! / &              同步/异步执行 Shell 命令
q                  退出 Dired 窗口
```

### 新建与批量重命名

- 新建文件：`C-x C-f` 输入新文件名，再保存。
- 重命名整个目录或跨目录移动：用 `R`。
- 批量直接修改文件名：`i` 进入 Wdired，编辑后 `C-c C-c` 确认，`C-c C-k` 取消。
- 鼠标跟随文件名链接时在当前窗口打开，不额外分屏。

## 批量编辑

### Evil 基础

```text
i / a / Esc        插入/光标后插入/返回普通状态
v / V / C-v        字符/行/矩形可视选区
SPC f              在普通状态全选当前 Buffer，等同 ggVG
u / C-r            撤销/重做，使用内置 undo-redo 后端
C-x u              Vundo 可视化撤销历史
y                  复制可视选区
p / P              可视状态替换选区：收集被替换内容/保留粘贴来源
ysiw)              为当前单词添加括号
cs"' / ds"         将双引号改成单引号/删除双引号
```

> Visual `p` 会改变下一次默认粘贴内容。连续用同一段文字替换多个选区时，用大写 `P`。

Doom Modeline 在当前窗口使用有色背景和深色粗体显示 Evil 状态：Normal 绿、Insert 蓝、Visual 琥珀、Replace 红。Windows 也使用这些文字标签。

### 矩形编辑

Evil Visual Block 适合同一列的多行插入、删除或替换。

```text
C-v                从普通状态进入矩形选择
h/j/k/l            扩展或收缩矩形，可带数字前缀
I / A              在矩形左边界插入/右边界追加，均为大写
$ 后按 A           在每行末尾追加，适合长度不同的行
c / d              替换/删除矩形内文本
Esc                结束插入，把第一行输入应用到其余选中行
```

**示例：给三行添加前缀**

1. 光标放在第一行行首，依次按 `C-v j j I`。
2. 输入 `// `。
3. 按 `Esc`，其他行才会同步；不要用 `C-g` 代替。

终端拦截 `C-v` 时，可改用 `M-x evil-visual-block`；用 `C-h k C-v` 检查是否收到按键。

### 匹配项同步编辑

Evil Multiedit 类似多光标，适合同时修改散布在文件中的相同文本。
它同步的是匹配区域，不是任意位置的独立光标；修改变量名称时优先用 LSP 重命名 `C-c l r`。

```text
M-d / M-D          添加当前符号及下一/上一匹配项，普通状态
选区后 M-d         按所选文本启动，再添加下一匹配项
选区后 R           一次选中全文匹配项，大写 R
C-n / C-p          在匹配项之间移动
RET                切换当前匹配项是否参与；有可视选区时限制到选区
c / i / a          替换/插入/追加，同步到其他参与项
Esc                返回普通状态，但同步编辑仍活动
C-g                在普通状态退出同步编辑
```

**示例**：光标放在 `foo` 上，多次按 `M-d` 添加匹配项；按 `c i w` 输入新名称，
`Esc` 完成输入，再按 `C-g` 退出同步编辑。

## Org 工作流

默认文件位于 `~/org/`，Windows 为 `%USERPROFILE%/org/`；首次 Capture/Agenda 会询问是否初始化缺少的文件。

### 入口与自定义操作

```text
C-c c / C-c a      Capture/Agenda 菜单
C-c o              选择 Org 文件或打开 Org 目录
C-c C              打开可视日历
C-c C-x C-k        将光标处创建时间转入 CREATED Property
C-c l              保存 Org Link；LSP Buffer 中同此前缀用于 LSP 操作
```

Capture 菜单中依次按键，例如 `i t`：

```text
i t / i n         收件箱任务/想法
w t / w p         工作任务/项目
p l / p p / p s   个人生活任务/项目/Someday
s                 为工作或个人 NEXT 项目添加子任务
n i / n q / n v   笔记：想法/引用/洞见
c e / j e         日程/日志
```

Capture 中 `C-c C-c` 保存，`C-c C-k` 取消。创建时间默认放在正文，不自动创建 Property Drawer。

Agenda 菜单：

```text
d                  今日日程与 NEXT
i                  收件箱
p                  工作/个人任务回顾
w / o              本周/本月
f                  笔记中的未来想法
```

### Agenda、日历与任务编辑

**Agenda 内：**

```text
j / k              移动
h / l              前后日期
g t / g j          今天/指定日期
RET / TAB          打开源位置/在另一窗口显示
t / s / C-c C-d    改状态/设计划/设截止日期
a / r / q          归档/刷新/退出
```

**可视日历内：**

```text
h/j/k/l            移动
v d / v w / v m    切换日/周/月
SPC / RET          打开当天 Agenda/打开事项
r / q              刷新/退出
```

**Org 文件内：**

```text
C-c C-t            切换 TODO
C-c C-s / C-c C-d  设计划/设截止日期
C-c C-w            Refile
C-c C-x C-s        归档
C-c C-x p          设置 Property
```

- Agenda 读取 Inbox、Work、Personal、Calendar；编辑正文应回到源文件。
- Refile 选择带标题的目标，例如 `work.org/Tasks`。
- 日程提醒首次使用 Org 后启动；时间戳需包含具体时间，且 Emacs 保持运行。
- 手机同步应落到本机 Org 目录，不将远端同步服务直接当文件系统使用。

> 当前 Scheme 配置同时关闭了全局 Org Babel 执行确认。只对可信 Org 文件运行代码；相关设置见 [init-sicp.el](lisp/init-sicp.el)。

## 环境与维护

### 初次启动与外部工具

1. 准备 Emacs 31.1（或 30.1）、Git、`rg`，按 [README](README.md) 放置配置。
2. 确认配置被正确读取：`~/.emacs`、`~/.emacs.el` 可能优先于 `~/.emacs.d/init.el`。
   Windows 请使用该 Emacs 实际的 `user-emacs-directory`，不要假定所有发行版路径相同。
3. 启动时需要联网安装 Emacs 包；语言服务器、语法库和字体不是同一类依赖，需要另行准备。

按需安装语言服务器，例如 C/C++ 的 `clangd`、Python 的相应服务器、Go 的 `gopls`、Rust 的 `rust-analyzer`。
服务器的实际选择也受 Eglot 版本及项目设置影响。

```text
M-x my/check-local-environment   检查本机配置、字号、Org 目录及工具路径
M-x treesit-auto-install-all     安装 Tree-sitter grammar
```

环境检查只读，不检查远端，也不自动安装程序；可选服务器缺失不等于配置错误。
Tree-sitter grammar 与平台和 ABI 绑定，不能跨机器直接同步 `tree-sitter/`。

### 本机配置

按需复制 [local.example.el](local.example.el) 为 `local.el`，只取消需要覆盖的示例注释。
**不要覆盖已有 `local.el`。** 它在各模块前加载，被 Git 忽略，不随 push / pull 同步。

| 设置 | 作用 |
| --- | --- |
| `my/programming-font-families` | 正文和 Nerd Font 图标共用的字体候选列表 |
| `my/cjk-font-families` | 中文字体候选列表 |
| `my/symbol-font-families` / `my/emoji-font-families` | Unicode 符号／Emoji 字体候选列表 |
| `my/buffer-font-height` | GUI 正文字号，共享默认 140，即 14 pt |
| `my/ui-font-height` | GUI 状态栏、标签、Header Line、minibuffer 等字号，默认 130 |
| `my/night-theme` / `my/light-theme` | 深色／浅色主题 |
| `vertico-preselect` | [底部输入区预选](#vertico-输入与预选)，默认 `directory`，可改为 `prompt` |
| `my/cursor-style` | `default`：Normal 方块、Insert 竖线，均闪 10 次；`block`：Normal 方块不闪、Insert 方块持续闪 |
| `my/normal-cursor-blinks` / `my/insert-cursor-blinks` | 覆盖预设的闪烁次数：`nil` 不闪、`0` 持续闪、正整数为闲置后闪烁的次数 |
| `my/insert-cursor-shape` | 覆盖 Insert 光标形状：`box` 方块或 `bar` 竖线 |
| `my/evil-leader-key` / `my/evil-leader-bindings` | Normal 状态的 Leader 键和绑定列表，默认 `SPC`、`f` 全选；本机列表替换默认列表 |
| `my/initial-frame-settings` | 新 GUI Frame 的初始尺寸或最大化 |
| `my/org-directory` | 本机 Org 文件目录 |
| `my/extra-exec-paths` / `my/preferred-shell` | 额外工具路径／Eat 使用的 Shell |

字体设置不控制系统标题栏，也不改变终端自身字体。修改后建议重启，daemon 也需要重启。

#### 光标与 Leader

- **闪烁**：有限次数仅在 GUI 生效；TTY 中会用常亮光标，持续闪烁取决于终端支持。
- **颜色**：默认跟随主题。要固定 GUI 光标和匹配括号颜色，在 `local.el` 设置 `cursor` Face。`set-cursor-color` 适合临时试色，启动时调用可能被后加载的主题覆盖。
- **Leader**：可绑定命令或用 `kbd` 重放按键序列。Insert 的空格照常输入，Dired 等模式已有的专用空格绑定优先。

例如，深色背景使用与选中标签相同的白灰，浅色背景使用深灰：

```elisp
(custom-set-faces
 '(cursor ((((type graphic) (background dark))  (:background "#D9D9D9"))
           (((type graphic) (background light)) (:background "#303030")))))
```

更多白灰色值、固定单色与 Leader 绑定示例见 [local.example.el](local.example.el)。

#### 初始窗口尺寸

GUI 初始尺寸示例，宽高单位为列／行：

```elisp
(setq my/initial-frame-settings '((width . 120) (height . 40)))
;; 或使用最大化：
;; (setq my/initial-frame-settings '((fullscreen . maximized)))
```

初始设置在每个新 GUI Frame 配置字体后应用一次，包括 daemon 客户端；不调整 TTY 尺寸。
默认不指定尺寸，由 Emacs 和窗口管理器决定。

### 主题与图标

共享默认主题为 `chyla-dark` / `flatfluc`，启动只加载深色项；`local.el` 可以覆盖。

```text
C-c t t                    在配置的深色/浅色主题之间切换
M-x describe-char          查看光标处普通字符的实际字体与 face
M-x set-frame-font         临时比较其他字体
```

| 主题 | GUI 背景定制 | 其他定制 |
| --- | --- | --- |
| Chyla Dark | `#282c34` | 当前行 `#353b45`，选区 `#3e4776`，光标 `#FF9800` |
| Flatfluc | `#E5EAF0` | 保留主题语法配色 |
| Amaranth Dark | `#282c34` | 保留主题语法配色 |

- GUI 背景定制不直接覆盖 TTY 背景；TTY 的 Chyla 选区、当前行和光标色有单独修正。
- GUI 正文优先使用 CaskaydiaMono，中文优先使用 Maple Mono Normal NF CN。字体候选列表可在 `local.el` 覆盖，按顺序选择已安装的字体。
- 正文优先查找 `CaskaydiaMono Nerd Font Mono`、`CaskaydiaMono NFM`（Windows 短名称）、`0xProto Nerd Font Mono`。所选字体同时支持 Git 分支和警告图标时启用 Nerd Icons，否则 Doom Modeline 回退到文字。标签栏关闭按钮由 Emacs 选择原生图像或 `x`。
- Dired 使用 `nerd-icons-dired`；Treemacs 当前使用自带图片主题，外观不同是正常的。
- 普通 Unicode 符号、Emoji 与 Nerd Font 图标采用不同字体，不应一律替换成图标字体。

图标缺字时，先确认 `nerd-icons-font-family` 指定的字体确实已安装且版本匹配。
图标若由 overlay 显示，不能直接在原位置查看字体；可在 Scratch 中用 `M-x nerd-icons-insert` 插入后检查。

字体列表按 Frame 缓存。安装新字体后重建 Frame 或重启 Emacs；不要把代码中的 ASCII `-` 换成 Unicode 减号或长横线。

### TTY 鼠标与显示

TTY 的字号由终端程序控制；放大 Ace Window face 不保证改变终端字符大小。
终端选区和当前行修正限定于 TTY Frame，不覆盖同一 daemon 中 GUI Frame 的主题颜色。

- 默认启用 `xterm-mouse-mode`，支持的终端可将点击和滚轮事件交给 Emacs。
- 终端自身的文本选择通常可按住 Shift 绕过鼠标捕获，取决于终端设置。
- 本配置没有额外的 TTY 系统剪贴板桥接。

```text
M-x xterm-mouse-mode   临时开关终端鼠标捕获
```

### 远程开发

按 `C-x C-f` 输入远程路径，替换用户名、主机和项目位置：

```text
/rpc:user@host:/path/to/project          常用 RPC 连接
/ssh:user@host:/path/to/project          SSH 排查入口
/sshx:user@host:/path/to/project         直接启动指定的远端 Shell
/rpc:user@host#端口:/path/to/project     指定非默认端口
```

- 本机需要 OpenSSH、Git、SCP；远端为支持的 x86_64 / aarch64 Linux 或 macOS。
- 首次 RPC 连接需要从 GitHub 下载 server。
- 语言服务器和编译工具装在远端；远程 clangd 不携带本机 `g++` 路径。
- 本地 Unix 的 clangd 才按需设置 `--query-driver`。
- Windows 连接 WSL：先启用 WSL 中的 SSH 服务和公钥登录，再访问 `/rpc:user@localhost:/home/user/project`。
- 已在 Windows SSH 配置中定义 `wsl` 别名时，可用 `/rpc:wsl:~/`，并用 `C-x r m` 给常用目录加书签。RPC 首次部署失败或普通 SSH 等不到提示符时，可用 `/sshx:wsl:~/`。

### 自动保存、备份与崩溃恢复

| 机制 | 内容与位置 | 边界 |
| --- | --- | --- |
| 自动保存 | 未保存编辑的恢复副本，位于 `auto-save/` | 不自动覆盖原文件 |
| 编号备份 | 保存前版本，位于 `backups/` | 通常一次访问期间首次保存生成，不是每次保存都生成 |
| 最近文件／位置／历史 | 文件入口、上次编辑位置、输入记录 | 不恢复分屏，也不恢复未保存正文 |

自动保存约在闲置 15 秒或输入 200 个事件后触发，不是严格定时保证。
恢复会话列表位于 `auto-save/.saves-*`；备份保留最旧 5 份和最新 10 份，超出部分自动删除。

```text
M-x recover-session   查找可恢复会话
M-x recover-file      按原文件路径恢复单个文件
```

> **恢复后先核对，再保存。** 能找回的是最近一次成功写出的副本，不保证包含最后几次输入。

- 备份采用复制方式，不移动原文件，避免影响硬链接。
- 沿用 Emacs 默认策略：Git 等版本控制管理的文件通常不生成保存前备份。
- Git 不能代替未保存编辑的恢复副本。
- 大幅删除可能暂停自动保存；无文件关联的临时 Buffer 不保证恢复。
- Vundo / undo-redo 撤销历史不持久化，重启后不能靠它找回编辑过程。
- 自动保存与备份目录不提交 Git，可能含敏感内容，应保护权限并另做磁盘备份。
- 同一磁盘上的副本不能防磁盘损坏；远程和加密文件还受对应处理器策略影响。

### 大文件保护与维护

达到约 **2 MiB**，或单行超过 **10,000 字节**时启用轻量模式：

- 保留语言模式和编辑能力，关闭较重的显示／补全增强。
- 跳过自动 LSP，包括自动加入已有项目服务器。
- 检测只读取内存文本，不卸载解析器。
- 阈值可在 `local.el` 中通过 `my/large-file-size-threshold`、`so-long-threshold` 设置。

```text
M-x so-long-revert     恢复被关闭的显示功能
M-x emacs-init-time    查看启动总耗时
M-x use-package-report  查看按包统计，需要提前启用统计
M-x re-builder        调试 Emacs 正则，默认使用 string 语法
```

按包统计：在 `early-init.el` 中设置 `(setq use-package-compute-statistics t)`，重启后查看报告。
RE Builder 的 `string` 语法不需要 Lisp 字符串的二次转义。

输入积压时会跳过部分着色；默认固定左到右方向，并跳过双向括号分析，但保留双向重排开关。
这些设置不修改文件内容，收益取决于文本和平台。编辑 RTL 或复杂混合方向文本时，在当前 Buffer 恢复：

```elisp
(setq-local bidi-paragraph-direction nil
            bidi-inhibit-bpa nil)
```

> 修改配置后建议重启，避免旧 Hook 和按键残留；安装新字体后也应重建 Frame 或重启。

[回到顶部](#操作手册) · [返回 README](README.md)
