# video-editor skill · Mac 安装

在 Mac 的「终端」里粘贴运行：

```bash
curl -fsSL https://raw.githubusercontent.com/michele715/michele-XIAN/claude/video-editor-skill-setup-svwkvx/video-editor-setup/setup-mac.sh | bash
```

仓库是私有的话，先把仓库克隆到本地，再运行 `bash video-editor-setup/setup-mac.sh`。

脚本会装好：Homebrew、ffmpeg、whisper-cpp、Node、Google Chrome、hyperframes、puppeteer-core、Pillow、whisper 模型（约 1.6GB），
把 skill 放到 `~/.claude/skills/video-editor`，最后运行 skill 自带的 `doctor.sh` 自检。可以重复运行，已装的会跳过。

装完重启 Claude Code，说「剪一下这个视频」即可。成片默认输出到 `~/Movies/<系列>/<视频代号>/`。

更新 skill：再跑一遍脚本，或 `cd ~/.claude/skills/video-editor && git pull`。
