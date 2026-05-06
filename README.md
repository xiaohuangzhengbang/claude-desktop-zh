# Claude Desktop 中文语言包 🇨🇳

[![GitHub release](https://img.shields.io/github/v/release/YOUR_USERNAME/claude-desktop-zh)](https://github.com/YOUR_USERNAME/claude-desktop-zh/releases)
[![License](https://img.shields.io/github/license/YOUR_USERNAME/claude-desktop-zh)](LICENSE)

Claude Desktop 的社区中文语言包。由于官方未内置中文，本项目提供了完整的中文翻译文件及一键安装脚本。

> **状态**: 约 49% 的 UI 字符串已翻译（包括所有常用菜单、按钮和设置项），剩余部分为英文。

---

## 📦 文件内容

| 文件 | 说明 | 翻译进度 |
|------|------|---------|
| `translations/ion-dist/i18n/zh-CN.json` | 主界面 UI 翻译 (13227条) | ~49% |
| `translations/ion-dist/i18n/zh-CN.overrides.json` | 翻译覆盖配置 | 100% |
| `translations/ion-dist/i18n/statsig/zh-CN.json` | 统计相关翻译 | 100% |
| `translations/resources/zh-CN.json` | Electron 后端翻译 (361条) | 100% |

## 🚀 安装方法

### 方法一：一键安装（推荐）

1. 下载本项目到本地
2. 右键 `install.ps1` → **以 PowerShell 运行**（管理员）
3. 等待安装完成
4. 重新打开 Claude Desktop
5. 进入 **Settings → Language → 选择 "中文"**

### 方法二：手动安装

1. **完全退出 Claude Desktop**（右下角托盘 → 右键 → 退出）
2. **以管理员身份打开 PowerShell**
3. 执行以下命令：

```powershell
# 取所有权
takeown /f "C:\Program Files\WindowsApps\Claude_*" /r /d y
icacls "C:\Program Files\WindowsApps\Claude_*" /grant "$env:USERNAME:(OI)(CI)F" /t

# 复制翻译文件
Copy-Item -Path "translations\resources\zh-CN.json" -Destination "C:\Program Files\WindowsApps\Claude_*\app\resources\zh-CN.json"
Copy-Item -Path "translations\ion-dist\i18n\zh-CN.json" -Destination "C:\Program Files\WindowsApps\Claude_*\app\resources\ion-dist\i18n\zh-CN.json"

# 修改配置
$config = "$env:LOCALAPPDATA\Packages\Claude_*\LocalCache\Roaming\Claude\config.json"
$c = Get-Content $config -Raw | ConvertFrom-Json
$c.locale = "zh-CN"
$c | ConvertTo-Json | Set-Content $config
```

4. 重新打开 Claude Desktop → Settings → Language → 选择 "中文"

## ⚠️ 注意事项

- 需要 **管理员权限** 才能安装（因为要修改 MSIX 包内的文件）
- Claude Desktop 更新后需要重新安装语言包
- 由于 MSIX 包签名保护，安装后部分文件所有权会变更
- 如果 Claude 更新后语言包失效，重新运行 install.ps1 即可

## 🔧 工作原理

Claude Desktop 使用 MSIX 包格式安装，包含两套翻译系统：
1. **resources/\*.json** - Electron 后端的 361 条翻译
2. **ion-dist/i18n/\*.json** - 前端 UI 的 13227 条翻译（主界面）

本项目通过：
- 替换/新增翻译文件
- 修改 JS 中的语言列表（添加 zh-CN 支持）
- 修改 locale 配置

来实现完整的中文支持。

## 🤝 贡献

欢迎提交 PR 改进翻译质量！翻译文件位于 `translations/` 目录下。

### 改进翻译

你可以直接编辑 `zh-CN.json` 文件，将英文值替换为中文翻译。翻译规则：
- 保留 `{变量名}` 格式的模板变量
- 保留 HTML 标签
- 保持标点符号一致

## 📄 许可证

MIT License

---

# Claude Desktop Chinese Language Pack 🇨🇳

Community-driven Chinese language pack for Claude Desktop.

**Status**: ~49% of UI strings translated (covering all common menus, buttons, and settings). Remaining strings are in English.

## Installation

1. Download this project
2. Right-click `install.ps1` → **Run with PowerShell** (as Administrator)
3. Restart Claude Desktop
4. Go to **Settings → Language → Select "中文"**

## How it works

This pack modifies Claude Desktop's MSIX package to add `zh-CN.json` translation files and enables Chinese as a selectable language option.

## Notes

- Administrator privileges required
- Reinstall after Claude Desktop updates
