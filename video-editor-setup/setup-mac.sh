#!/bin/bash
# video-editor skill · Mac 一键安装
# 用法：bash setup-mac.sh
# 可重复运行：已装的会跳过，skill 已存在则 git pull 更新。

set -u
SKILL_DIR="$HOME/.claude/skills/video-editor"
MODEL="$HOME/.whisper-models/ggml-large-v3-turbo.bin"

step() { printf "\n\033[36m▶ %s\033[0m\n" "$1"; }

if [ "$(uname)" != "Darwin" ]; then
  echo "这个脚本只给 macOS 用。"; exit 1
fi

# 1. Homebrew
step "检查 Homebrew"
if ! command -v brew >/dev/null 2>&1; then
  echo "没装 Homebrew，开始安装（会要你输入开机密码）..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Apple 芯片装在 /opt/homebrew，Intel 在 /usr/local
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [ -x "$b" ] && eval "$("$b" shellenv)" && break
  done
  if ! grep -q 'brew shellenv' "$HOME/.zprofile" 2>/dev/null; then
    echo "eval \"\$($(command -v brew) shellenv)\"" >> "$HOME/.zprofile"
  fi
fi
command -v brew >/dev/null 2>&1 || { echo "Homebrew 安装失败，请手动装好后重跑。"; exit 1; }

# 2. 克隆 / 更新 skill
step "安装 video-editor skill 到 $SKILL_DIR"
mkdir -p "$HOME/.claude/skills"
if [ -d "$SKILL_DIR/.git" ]; then
  git -C "$SKILL_DIR" pull --ff-only
else
  git clone https://github.com/lainshao/video-editor.git "$SKILL_DIR"
fi

# 3. 命令行工具
step "安装 ffmpeg / whisper-cpp / node"
for f in ffmpeg whisper-cpp node; do
  brew list --formula "$f" >/dev/null 2>&1 && echo "  $f 已装" || brew install "$f"
done

# 4. Chrome（动画 / 标题卡渲染要用系统 Chrome）
step "检查 Google Chrome"
if [ -x "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" ]; then
  echo "  Chrome 已装"
else
  brew install --cask google-chrome
fi

# 5. Node 依赖
step "安装 hyperframes 和 puppeteer-core"
command -v hyperframes >/dev/null 2>&1 && echo "  hyperframes 已装" || npm install -g hyperframes
(cd "$SKILL_DIR/recipes" && npm install)

# 6. Python 依赖（字幕模块只要 Pillow）
step "安装 Pillow"
if python3 -c "from PIL import Image" 2>/dev/null; then
  echo "  Pillow 已装"
else
  python3 -m pip install --user -r "$SKILL_DIR/subtitle/requirements.txt" \
    || brew install pillow
fi

# 7. whisper 模型（约 1.6GB，断了重跑会续传）
step "下载 whisper 模型（约 1.6GB）"
mkdir -p "$HOME/.whisper-models"
if [ -f "$MODEL" ] && [ "$(stat -f%z "$MODEL")" -gt 1500000000 ]; then
  echo "  模型已存在"
else
  curl -L -C - -o "$MODEL" \
    https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo.bin
fi

# 8. 交付目录
mkdir -p "$HOME/Movies"

# 9. 自检
step "运行 skill 自带的环境自检"
bash "$SKILL_DIR/recipes/doctor.sh"
status=$?

echo ""
if [ $status -eq 0 ]; then
  echo "装好了。重启 Claude Code（或开新会话），说「剪一下这个视频」就能用。"
else
  echo "还有项目没通过，看上面带 ✗ 的行。把整段输出发给 Claude 帮你排查。"
fi
exit $status
