<div align="center">

<img src="docs/images/banner.png" alt="CLAUDE RC 横幅" width="640">

# Claude RC Launcher

**在 Windows Terminal 中一键打开、外观清晰的 `claude remote-control` 专用窗口。**

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Platform: Windows](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0078D6)
![PowerShell 5.1 | 7](https://img.shields.io/badge/PowerShell-5.1%20%7C%207-5391FE)
![Unofficial](https://img.shields.io/badge/Anthropic-%E9%9D%9E%E5%AE%98%E6%96%B9-lightgrey)

[English](README.md) | [日本語](README.ja.md) | **简体中文** | [한국어](README.ko.md)

</div>

---

## 简介

借助 [Claude Code 远程控制(Remote Control)](https://code.claude.com/docs),你可以在手机或浏览器上操作运行在电脑上的 Claude Code 会话。但它只有在终端里的 `claude remote-control` 命令持续运行时才可用,而那个终端标签页很容易被误关。

**Claude RC Launcher** 为这条命令提供一个专属、易于辨认的"家":

- 使用独立的 Windows Terminal **配置文件和窗口**,不会和日常工作的标签页混在一起;
- 提供**桌面/任务栏快捷方式**:点击后打开窗口;如果窗口已经在运行,则直接把它切换到前台,不会再启动第二个;
- 带有 Claude 风格的**外观**:偏暖的深色配色、橙色光标、带小吉祥物的大号 `CLAUDE RC` 横幅,以及专属图标。

## 演示

<div align="center">
<img src="docs/images/screenshot.png" alt="Claude Remote Control 窗口截图" width="860">
</div>

> 截图中的用户名、文件夹路径、会话名称和连接 URL 已用马赛克遮挡。

## 特性

- **专用窗口与配置文件**:"Claude Remote Control" 会出现在 Windows Terminal 的新建标签页菜单中。
- **打开或切到前台的快捷方式**:点击一次启动,再次点击则恢复并置顶同一个窗口,最小化的窗口也会被还原。
- **安装安全**:配置文件通过 Windows Terminal 的 [JSON 片段扩展](https://learn.microsoft.com/windows/terminal/json-fragment-extensions)添加,因此不会改写你自己的 `settings.json`。
- **干净卸载**:一个脚本即可删除它创建的全部内容。
- **纯 PowerShell**:没有编译好的二进制文件,也不需要额外运行时,运行前可以通读每一行代码。

## 环境要求

| 项目 | 说明 |
| --- | --- |
| Windows 10 / 11 | 在 Windows 11 上开发并测试 |
| [Windows Terminal](https://aka.ms/terminal) | 已在 1.24 上测试 |
| [PowerShell 7](https://aka.ms/powershell)(推荐) | 找不到 `pwsh` 时回退到 Windows PowerShell 5.1 |
| [Claude Code](https://code.claude.com/docs) CLI | `claude` 需在 `PATH` 中,并且已使用包含远程控制功能的套餐登录(已在 2.1.x 上测试) |

## 安装

```powershell
git clone https://github.com/kiryuin0121/claude-rc-launcher.git
cd claude-rc-launcher
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

没有 `git`?请从仓库页面下载 ZIP 并解压,然后在解压出的文件夹中运行最后一条命令。

想先预览?加上 `-WhatIf`,只显示将要执行的操作,不做任何更改。

安装程序会做这些事:

1. 把脚本和图标复制到 `%LOCALAPPDATA%\claude-rc-launcher`。
2. 把 Windows Terminal 片段写入 `%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\claude-rc-launcher\`(配置文件和 `Claude RC` 配色方案)。
3. 在桌面创建 **Claude Remote Control** 快捷方式。
4. 仅当你的 `settings.json` 中有 `"showTerminalTitleInTitlebar": false` 时,才把它改为 `true`,并保留备份(`settings.json.claude-rc-backup`)。快捷方式通过窗口标题来查找窗口,因此需要此设置。可用 `-NoTitlebarPatch` 跳过。

如果新的配置文件没有出现在列表中,请完全退出 Windows Terminal 后重新启动。

## 使用方法

- **在 Windows Terminal 中**:打开新建标签页的下拉菜单,选择 **Claude Remote Control**。
- **通过快捷方式**:双击桌面上的 **Claude Remote Control**。之后再次点击,只会把已有窗口切到前台。
- **固定到任务栏**:右键桌面快捷方式 → *显示更多选项* → *固定到任务栏*。请固定**快捷方式**,而不是正在运行的窗口——固定正在运行的窗口,固定的是 Windows Terminal 本身。

首次使用时,Claude Code 会询问是否信任该文件夹,以及是否启用远程控制。回答 `y` 后,即可通过 Claude 手机应用或 <https://claude.ai/code> 连接。

## 工作原理

```
 桌面 / 任务栏快捷方式
        │  powershell -WindowStyle Hidden -File open-claude-rc.ps1
        ▼
 是否已有标题为 "Claude Remote Control" 的窗口? ──有──► 还原并切到前台
        │ 没有
        ▼
 wt -w new -p {配置文件 GUID}   (配置文件来自片段 JSON)
        ▼
 pwsh -File rc-banner.ps1  ──►  绘制横幅  ──►  claude remote-control
```

| 文件 | 作用 |
| --- | --- |
| `install.ps1` / `uninstall.ps1` | 安装 / 卸载 |
| `src/rc-banner.ps1` | 绘制横幅,然后运行 `claude remote-control` |
| `src/open-claude-rc.ps1` | 打开窗口,或把已有窗口切到前台 |
| `assets/claude-rc.{ico,png}` | 快捷方式和配置文件使用的图标 |

## 自定义

安装后的文件位于 `%LOCALAPPDATA%\claude-rc-launcher`(重新运行 `install.ps1` 会覆盖它们)。

- **横幅 / 标语**:编辑 `rc-banner.ps1`。大号字母只是普通文本块,你可以换成用 figlet 风格字体生成的任意文字。
- **`claude remote-control` 的额外选项**:编辑 `rc-banner.ps1` 的最后一行(例如 `claude remote-control --name "Home PC"`)。可用选项见 `claude remote-control --help`。
- **配色、光标、起始文件夹**:编辑上述片段文件夹中的 `claude-rc.json`,然后重启 Windows Terminal。把 `startingDirectory` 设为项目文件夹(而不是主目录),还能避免每次启动都出现信任确认,因为 Claude Code 不会保存对主目录的信任。
- **图标**:安装前替换 `assets/` 中的两个文件。

## 卸载

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

这会删除片段、安装文件夹和桌面快捷方式。任务栏上固定的快捷方式请手动取消固定。如果安装程序修改过标题设置,备份文件会保留在 `settings.json` 旁边,以便你需要时还原。

## 疑难解答

<details>
<summary>点击固定的图标没有反应</summary>

- 请确认固定的是**快捷方式**(见"使用方法"),而不是正在运行的 Windows Terminal 窗口。
- 快捷方式通过标题查找窗口,这要求 Windows Terminal 的 `settings.json` 中有 `"showTerminalTitleInTitlebar": true`。请重新运行 `install.ps1`(不要加 `-NoTitlebarPatch`),或自行设置。
</details>

<details>
<summary>新建标签页菜单中没有该配置文件</summary>

关闭所有 Windows Terminal 窗口后重新启动。片段会在 Windows Terminal 加载设置时被读取。
</details>

<details>
<summary>横幅显示错乱或没有对齐</summary>

大号字母使用了方块字符和制表符(框线字符)。请使用包含这些字符的等宽字体,例如默认的 Cascadia Mono。缺少这些字形、或以双倍宽度绘制它们的字体(部分像素/点阵字体如此)可能会让标志变形。
</details>

<details>
<summary>任务栏图标是旧的或显示为通用图标</summary>

取消固定后重新固定该快捷方式。另外,**正在运行的窗口**对应的按钮始终显示 Windows Terminal 的图标,这是 Windows Terminal 的限制。
</details>

<details>
<summary>每次启动都会问"是否信任此文件夹?"</summary>

默认工作文件夹是你的主目录,而 Claude Code 不会保存对主目录的信任。请把 `claude-rc.json` 中的 `startingDirectory` 改为某个项目文件夹,并回答一次 `y`。
</details>

## 参与贡献

欢迎提交 Issue 和 Pull Request。请保持脚本同时兼容 Windows PowerShell 5.1 和 PowerShell 7,并以**带 BOM 的 UTF-8** 保存(横幅包含非 ASCII 字符)。添加截图时,请遮挡所有个人信息。

## 免责声明

这是一个**非官方的社区项目**,与 Anthropic 无关,也未获得其认可或赞助。"Claude"、"Claude Code" 以及相关名称、标志和吉祥物是 Anthropic 的商标或财产。`assets/` 中的图标以及横幅中绘制的吉祥物源自 Anthropic 的作品,为方便使用而提供,**不**适用 MIT 许可证。如果你不想使用它们,请替换 `assets/` 中的文件以及 `src/rc-banner.ps1` 中的吉祥物行。如果你是权利人并希望移除相关内容,请提交 Issue。

## 许可证

脚本和文档采用 [MIT](LICENSE) 许可(适用范围见许可证文件中的说明)。

## 致谢

- [Windows Terminal](https://github.com/microsoft/terminal) 及其 JSON 片段扩展。
- 横幅中的大号字母使用 figlet 风格的方块字体 "ANSI Shadow" 渲染。
