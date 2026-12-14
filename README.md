# Emacs Configuration

面向 **Emacs 31.1**、兼容 **30.1** 的个人配置：Evil 编辑、原生开发工具、中文输入与 Org 工作流。
优先使用内置功能，补全适度自动化，格式按需整理。

[快速安装](#开始使用) · [本机配置示例](local.example.el) · [操作手册](Manual.md) · [配置模块](lisp/)

## 主要构成

| 功能 | 组件 |
| --- | --- |
| 编辑与撤销 | Evil、Evil Collection、Yasnippet、Vundo |
| 搜索与选择 | Vertico、Consult、Orderless、Marginalia、Embark |
| 代码开发 | Corfu、Cape；内置 Eglot、Flymake、Project、Compilation、Tree-sitter |
| 文件与窗口 | Dired、Treemacs、Tab Line、Tab Bar、Popper、Ace Window、Winner |
| Git | Magit |
| 中文与笔记 | Pyim 小鹤双拼、Org、Agenda、Calfw |
| 终端与远程 | Eat、Eshell、TRAMP、tramp-rpc |
| 界面 | 可切换深浅主题、Doom Modeline、Nerd Icons、Dashboard |

## 默认设定

- **编辑**：默认 4 格缩进，项目规则与已有文件风格优先；保存时不自动格式化。
- **Evil**：普通状态用 `SPC f` 按行全选；状态栏以彩色文字标签区分状态。Leader 和光标预设可在 `local.el` 覆盖。
- **补全**：编辑区用 Corfu，`Tab` 确认候选，`Enter` 换行；底部输入区用 Vertico，`C-n` / `C-p` 选择候选。
- **标签**：`Ctrl+Tab` 在当前分屏的同组 Buffer 间循环，`Ctrl+=` 在最近两个 Buffer 间切换；`C-x t 2` 新建独立的窗口布局。
- **首页**：书签 → 最近文件 → 项目，分别最多 10 / 10 / 6 项；不自动恢复历史布局。
- **平台**：Unix / WSL 使用 Eat，原生 Windows 使用 Eshell；GUI 优先使用 CaskaydiaMono，字体和路径可在 `local.el` 覆盖。
- **保护**：自动保存、编号备份，以及基于 So Long 的大文件轻量模式。

## 开始使用

准备 Emacs 31.1（或 30.1）、Git 和 `rg`。语言服务器、Tree-sitter grammar 及字体按需要另行安装。

先备份并移开或重命名已有配置目录，确保目标路径尚不存在，再克隆仓库。
Linux / macOS / WSL 示例：

```sh
git clone https://github.com/Brucewahaha/.emacs.d.git ~/.emacs.d
```

原生 Windows 可在 Emacs 中按 `M-:`，输入 `user-emacs-directory` 后回车，确认配置目录。已有 `~/.emacs` 或 `~/.emacs.el` 时也需检查加载优先级。

1. 可直接使用共享默认值。如需本机设置，复制 [local.example.el](local.example.el) 为 `local.el`，只取消所需代码的注释。已有 `local.el` 时只复制片段。
2. 首次启动 Emacs 时保持联网，等待配置所需的包安装完成。
3. 执行 `M-x my/check-local-environment` 检查工具路径和本机设置。

## 常用入口

| 想做什么 | 快捷键或文档 |
| --- | --- |
| 打开文件、选择候选 | `C-x C-f` · [Vertico 输入与预选](Manual.md#vertico-输入与预选) |
| 切换 Buffer 或布局 | `Ctrl+Tab`、`Ctrl+=`、`C-x t 2` · [标签与退出](Manual.md#标签与退出) |
| 调整字号、光标、Leader | [本机配置](Manual.md#本机配置) · [主题与图标](Manual.md#主题与图标) |
| 查看项目与日程 | [项目编译](Manual.md#项目编译) · [远程开发](Manual.md#远程开发) · [Org 工作流](Manual.md#org-工作流) |

## 配置结构

```text
early-init.el       启动前设置
init.el             模块加载入口
lisp/               按功能拆分的配置
  init-ui.el        字体、主题、状态栏及基础显示
  init-tabs.el      分屏内的 Buffer 标签、布局标签和关闭规则
  init-evil.el      Evil 状态、光标预设和 Leader
  init-enhance.el   Vertico、Consult 和 minibuffer 补全
  init-org.el       Capture、Agenda、日历和提醒
local.example.el    本机设置示例
Manual.md           日常操作与维护手册
```

`local.el`、已安装包、语法库和运行数据不随 Git 同步。修改配置后建议重启 Emacs。
