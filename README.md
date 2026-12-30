# 橘雪莉（Tachibana Sherry）OpenCore OpenCanopy 主题

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
[![OpenCore](https://img.shields.io/badge/OpenCore-1.0.x%20OpenCanopy-4A8FE5.svg)](https://github.com/acidanthera/OpenCorePkg)
[![Resolution](https://img.shields.io/badge/Resolution-2560%C3%971600%20HiDPI-FFF392.svg)](#)

将 GRUB 二次元主题 [**Tachibana_Sherry_Fedora_Grub_theme**](https://github.com/ylhcqN/Tachibana_Sherry_Fedora_Grub_theme)（[GNOME-Look #2369430](https://www.gnome-look.org/p/2369430)，作者 `ylhcq`）完整移植并深度适配至 **OpenCore（OpenCanopy）** 的 macOS 黑苹果开机引导主题。

> 本项目遵循上游 **GNU General Public License v3.0 (GPL-3.0)** 开源协议发布。  
> 角色 **橘雪莉（Tachibana Sherry）** 出自《魔法少女的魔女审判》（*Mahou Shoujo no Majo Saiban*），版权归 © Acacia 所有。

---

## 预览 / Preview

### 2560×1600（16:10 HiDPI）开机引导界面
![OpenCore 2560x1600 Preview](preview/preview_2560x1600.png)

### 全套 29 枚 OpenCanopy 主题图标
![Icons Sheet](preview/icons_sheet.png)

---

## 特性 / Features

- **原生 2560×1600（16:10 HiDPI）无拉伸重绘**：保留原版橘雪莉无损立绘、浅天蓝流星底纹（`#EEF4FB`）与矢车菊蓝城垛边框（`#94C4F3`）。
- **macOS 深度本地化**：
  - 左上角柠檬黄横幅：`誓死效忠Fedora` → **`誓死效忠macOS`**
  - 右上角斜向飘带：`I use Fedora, btw !` → **`I use macOS, btw !`**
  - 右侧巨幅背景徽标：Fedora `f` → 同色系斜倾 **Apple 标志**（`#92C8FE`）
  - 左下角提示条：`Use the up and down keys...` → **`Use the left and right keys to select, press Enter to confirm`**
- **全套 29 枚 HiDPI `.icns`（`ic07` 1x + `ic13` 2x，总计仅 2.4 MB）**：
  - 完整覆盖 OpenCore `GoldenGate` 全部 26 枚图标资源，并额外提供 `Apple.icns`、`ResetNVRAM.icns`、`Linux.icns`（支持 `OC_ATTR_USE_FLAVOUR_ICON`）。
  - 统一二次元天蓝/柠檬黄/薰衣草紫卡片视觉体系，专为浅色无框画布优化选中光环与阴影对比度。
- **附带完整 Swift 生成源码（`scripts/`）**：基于 macOS 原生 `CoreGraphics` / `CoreText` 零第三方依赖可复现构建。

---

## 安装指南 / Installation

### 方式一：ThinkBook 16p G6 Toolbox 一键切换（推荐）
如果你正在使用 [ThinkBook 16p 2025 (G6 ADR) Hackintosh](https://github.com/Yangcheng811/ThinkBook-16p-2025-G6-ADR-Hackintosh)，可直接在配套工具 [**ThinkBook 16p G6 Toolbox**](https://github.com/Yangcheng811/thinkbook-toolbox) 中一键切换本主题（内置附带，自动备份 `config.plist`）。

### 方式二：手动安装到任意 OpenCore 1.0.x EFI
1. 将本仓库中的 `TachibanaSherry` 目录复制到你的 EFI 分区：
   ```text
   EFI/OC/Resources/Image/Custom/TachibanaSherry/
   ```
2. 编辑 `EFI/OC/config.plist`：
   - **`Misc → Boot`**：
     - `PickerMode` = `External`
     - `PickerVariant` = `Custom\TachibanaSherry`
     - `PickerAttributes` = `145`（`0x91`，开启鼠标 + `OC_ATTR_USE_FLAVOUR_ICON` 自定义系统图标）
   - **`NVRAM → Add → 4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14`**：
     - `DefaultBackgroundColor` = `<data>+/TuAA==</data>`（十六进制 `FBF4EE00`，对应浅天蓝 `#EEF4FB`，可让 OpenCanopy 自动切换深色启动项标签文字并消除切换黑屏闪烁）
   - **`NVRAM → Delete → 4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14`**：
     - 添加字符串项 `DefaultBackgroundColor`（确保重启立即覆盖旧 NVRAM 值）
   - **`NVRAM → Add / Delete → 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102`（重要防白字）**：
     - 若你的 `config.plist` 中（或主板 NVRAM 中）存在 OpenCore 扩展键 `background-color`（常见默认值为纯黑 `<data>AAAAAA==</data>` / `00000000`），**OpenCore 1.0.x 会优先读取 `4D1FDA02-...:background-color` 并忽略 `DefaultBackgroundColor`**，导致浅色背景下启动项文字仍为白色几乎看不清！
     - 请务必将 `NVRAM → Add → 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102 → background-color` 同步改为 `<data>+/TuAA==</data>`（`FBF4EE00`）或删除该键，并在 `NVRAM → Delete → 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102` 中添加字符串项 `background-color`（使用 `OpenCanopy Theme Studio v1.0.1+` 自动切换时已自动同步处理这两个 GUID）。
   - **`UEFI → Output`**：
     - `Resolution` = `Max`，`UIScale` = `0`（自动 2x HiDPI）
3. 使用 `plutil -lint EFI/OC/config.plist` 校验无误后重启即可生效。

> 提示：本主题不修改任何 `.efi` 驱动文件，不影响 UEFI Secure Boot 签名。

---

## 致谢与许可 / Credits & License

- **上游原版 GRUB 主题**：`ylhcq` — [ylhcqN/Tachibana_Sherry_Fedora_Grub_theme](https://github.com/ylhcqN/Tachibana_Sherry_Fedora_Grub_theme) / [GNOME-Look #2369430](https://www.gnome-look.org/p/2369430)
- **角色版权**：橘雪莉（Tachibana Sherry）出自《魔法少女的魔女审判》，© Acacia
- **OpenCore 移植与重制**：[Yangcheng811](https://github.com/Yangcheng811)
- **开源协议**：[GNU General Public License v3.0 (GPL-3.0)](LICENSE)
