# Codex Vibe Learning

在 Windows 上用中文提问，让 Codex 一边解释，一边画出示意图。可以选中图文里的某句话继续问，也可以用自己的话复述，再对照图检查理解。

这是 [Tasihi89/vibe-learning](https://github.com/Tasihi89/vibe-learning) 的社区改编版，使用本机登录的 Codex，保留了原项目的图解、追问、复述和思维模型功能。与原版使用不同的默认端口和数据目录。

## Windows 一键安装

1. 在 Windows 10 或 11 x64 上安装并登录 Codex 桌面应用。也可使用支持 `codex app-server` 的已登录 Codex CLI。
2. 打开 [最新版本下载页](https://github.com/Lewis-xx/codex-vibe-learning/releases/latest)，在 **Assets** 中选择以 `Windows-x64-Setup.exe` 结尾的安装包。安装包内置 Node.js，无需另装。
3. 双击安装包。安装完成后，浏览器会打开 [学习首页](http://127.0.0.1:4180/)。下次直接双击桌面的 **Codex Vibe Learning**。

安装程序仅安装到当前 Windows 用户账户。安装包未签名，Windows 可能显示“未知发布者”。可用 PowerShell 的 `Get-FileHash` 命令核对安装包的 SHA-256 与同一发布页的 `SHA256SUMS.txt`。

安装版使用端口 `4180`，学习记录保存在 `%LOCALAPPDATA%\CodexVibeLearning\learning-data`。关闭网页后，服务会继续运行。需要停止时，在开始菜单的 **Codex Vibe Learning** 文件夹中选 **停止本机服务**。可在 Windows 设置的“应用”中卸载，学习记录会保留。

安装版与源码版各自保存记录，不会自动合并。如果从源码版迁移，请先停止两边的服务，备份两个数据目录，再把需要的项目文件夹复制到安装版数据目录，避免覆盖同名项目。

## 从源码运行

1. 安装并登录 Codex 桌面应用，或准备好已登录且支持 `codex app-server` 的 `codex.exe`。本版使用实验性 app-server 接口，已在 Windows 上用 Codex CLI `0.180.0-alpha.5.1` 和 Node.js 24 测试。
2. [下载 ZIP](https://github.com/Lewis-xx/codex-vibe-learning/archive/refs/heads/main.zip)，解压到可写的目录。也可以用下方的 Git 命令获取源码。
3. 双击解压后目录里的 `start.cmd`，浏览器会打开 [学习首页](http://127.0.0.1:4179/)。启动器会先查找 Codex 自带的 Node.js，找不到时使用系统的 `node.exe`。如果两者都没有，请安装 [Node.js](https://nodejs.org/) 24。无需运行 `npm install`。
4. 输入一个问题，例如「为什么两个四分之一等于二分之一？」，按回车。选中回答里没看懂的部分，点「问 Codex」继续追问。

关闭网页后，本机服务会继续运行。等回答和项目准备完成后，双击 `stop.cmd` 即可关闭服务。

### 从终端运行

如果系统里可以直接使用 `node`，也可以在 PowerShell 中运行以下命令。

```powershell
git clone https://github.com/Lewis-xx/codex-vibe-learning.git
Set-Location codex-vibe-learning
node serve.mjs
```

运行 `node serve.mjs stop` 关闭服务。运行 `node serve.mjs run` 可在前台查看日志。

## 数据和配置

服务只监听本机地址。提问需要联网，会使用你的 Codex 额度。新建项目时，回答问题和整理背景资料分别调用 Codex。问题、相关上下文和所用资料会交给 Codex 处理，请勿输入密码或密钥。

源码版的学习记录保存在程序目录**上一级**的 `learning-data` 文件夹中，包含各项目的 `topic.json`、`data/qa/` 和 `files/`。备份时请停止服务并复制整个数据目录。放在同一父目录下的多个源码副本默认会共享该目录。

源码版可按需在启动前设置以下环境变量。安装版固定数据目录和端口。

| 变量 | 用途 |
| --- | --- |
| `VIBE_LEARNING_HOME` | 指定独立的学习数据目录，建议使用绝对路径 |
| `VIBE_LEARNING_PORT` | 更改端口，停止服务时使用同一端口 |
| `VIBE_CODEX_EXE` | 自动检测失败时，指定 `codex.exe` 的完整路径 |
| `VIBE_LEARNING_NO_OPEN` | 设为 `1` 时仅启动服务，不自动打开网页 |

若网页无法提问，请确认 Codex 已登录，并检查数据目录中的 `server.log`。如果 Codex 桌面应用刚更新，先停止服务再重新启动。

## 构建 Windows 安装包

在 Windows x64 上准备 PowerShell 7、Git、.NET Framework 4.x 的 C# 编译器和 [NSIS 3.13](https://sourceforge.net/projects/nsis/files/NSIS%203/3.13/)。下载 [Node.js 24.24.0 官方 x64 压缩包](https://nodejs.org/dist/v24.24.0/node-v24.24.0-win-x64.zip)。在仓库根目录运行以下命令，按实际位置修改路径。输出目录需要是一个新路径。

```powershell
.\windows\build.ps1 -NodeZip '..\node-v24.24.0-win-x64.zip' -MakeNSIS '..\nsis-3.13\Bin\makensis.exe' -OutDir '..\release-1.0.0'
```

脚本会校验 Node.js 压缩包，编译启动器，并在输出目录生成单文件安装程序和 `SHA256SUMS.txt`。构建时仅收集运行所需的程序文件、许可证和版本库中的前端依赖。

## 贡献者

- [Tasihi89](https://github.com/Tasihi89) 开发了原版 Vibe Learning。
- [Lewis-xx](https://github.com/Lewis-xx) 维护并发布 Windows 版。
- [Codex](https://github.com/codex)（OpenAI 编程助手）参与了 Codex 接口适配、Windows 启动器和安装程序的开发及测试。

完整的提交统计见 [GitHub Contributors](https://github.com/Lewis-xx/codex-vibe-learning/graphs/contributors)。

## 来源和许可

基于 [Tasihi89/vibe-learning 的 a3c73c5 版本](https://github.com/Tasihi89/vibe-learning/tree/a3c73c5) 修改。Windows 版的 Codex 接口在 [codex.mjs](codex.mjs)，本地服务在 [serve.mjs](serve.mjs)。

[原版说明](README.upstream.md)、仓库内的 Mac 安装脚本和 Claude Code 技能文档作为上游参考保留。Windows 版请使用上面的启动步骤。

遵循 [MIT 许可证](LICENSE)。页面使用的开源库及各自的许可证见 [vendor](vendor/)。
