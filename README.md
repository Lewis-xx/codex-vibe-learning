# Codex Vibe Learning

在 Windows 上用中文提问，让 Codex 一边解释，一边画出示意图。可以选中图文里的某句话继续问，也可以用自己的话复述，再对照图检查理解。

这是 [Tasihi89/vibe-learning](https://github.com/Tasihi89/vibe-learning) 的社区改编版，使用本机登录的 Codex，保留了原项目的图解、追问、复述和思维模型功能。与原版使用不同的默认端口和数据目录。

## 在 Windows 上运行

1. 安装并登录 Codex 桌面应用，或准备好已登录且支持 `codex app-server` 的 `codex.exe`。本版使用实验性 app-server 接口，已在 Windows 上用 Codex CLI `0.180.0-alpha.5.1` 和 Node.js 24 测试。
2. [下载 ZIP](https://github.com/Lewis-xx/codex-vibe-learning/archive/refs/heads/main.zip)，解压到可写的目录。也可以用下方的 Git 命令获取源码。
3. 双击解压后目录里的 `start.cmd`，浏览器会打开 [学习首页](http://127.0.0.1:4179/)。启动器会先查找 Codex 自带的 Node.js，找不到时使用系统的 `node.exe`。如果两者都没有，请安装 [Node.js](https://nodejs.org/) 24。无需运行 `npm install`。
4. 输入一个问题，例如「为什么两个四分之一等于二分之一？」，按回车。选中回答里没看懂的部分，点「问 Codex」继续追问。

关闭网页后，本机服务会继续运行。等回答和项目准备完成后，双击 `stop.cmd` 即可关闭服务。

## 从终端运行

如果系统里可以直接使用 `node`，也可以在 PowerShell 中运行以下命令。

```powershell
git clone https://github.com/Lewis-xx/codex-vibe-learning.git
Set-Location codex-vibe-learning
node serve.mjs
```

运行 `node serve.mjs stop` 关闭服务。运行 `node serve.mjs run` 可在前台查看日志。

## 数据和配置

服务默认只监听本机地址 `127.0.0.1:4179`。提问需要联网，会使用你的 Codex 额度。新建项目时，回答问题和整理背景资料分别调用 Codex。问题、相关上下文和所用资料会交给 Codex 处理，请勿输入密码或密钥。

学习记录保存在程序目录**上一级**的 `learning-data` 文件夹中，包含各项目的 `topic.json`、`data/qa/` 和 `files/`。备份时请停止服务并复制整个数据目录。放在同一父目录下的多个副本默认会共享该目录。

可按需在启动前设置环境变量。

| 变量 | 用途 |
| --- | --- |
| `VIBE_LEARNING_HOME` | 指定独立的学习数据目录，建议使用绝对路径 |
| `VIBE_LEARNING_PORT` | 更改端口，停止服务时使用同一端口 |
| `VIBE_CODEX_EXE` | 自动检测失败时，指定 `codex.exe` 的完整路径 |
| `VIBE_LEARNING_NO_OPEN` | 设为 `1` 时仅启动服务，不自动打开网页 |

若网页无法提问，请确认 Codex 已登录，并检查数据目录中的 `server.log`。如果 Codex 桌面应用刚更新，先停止服务再重新启动。

## 来源和许可

基于 [Tasihi89/vibe-learning 的 a3c73c5 版本](https://github.com/Tasihi89/vibe-learning/tree/a3c73c5) 修改。Windows 版的 Codex 接口在 [codex.mjs](codex.mjs)，本地服务在 [serve.mjs](serve.mjs)。

[原版说明](README.upstream.md)、仓库内的 Mac 安装脚本和 Claude Code 技能文档作为上游参考保留。Windows 版请使用上面的启动步骤。

遵循 [MIT 许可证](LICENSE)。页面使用的开源库及各自的许可证见 [vendor](vendor/)。
