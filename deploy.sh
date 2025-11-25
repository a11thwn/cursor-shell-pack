#!/usr/bin/env bash
set -euo pipefail

echo ">> Cursor Shell Pack 部署开始"

# ---------- 0) 备份 ----------
ts=$(date +%Y%m%d-%H%M%S)
backup() {
  local f="$1"
  if [ -f "$f" ]; then
    cp "$f" "$f.bak-$ts"
    echo "备份 $f -> $f.bak-$ts"
  fi
}
backup "$HOME/.zshrc"
backup "$HOME/.zprofile"

mkdir -p "$HOME/.config"

# ---------- 1) 安装/准备 Homebrew ----------
if ! command -v brew >/dev/null 2>&1; then
  echo "安装 Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# 往 ~/.zprofile 写入 brew shellenv（若未写过）
if ! grep -q 'brew shellenv' "$HOME/.zprofile" 2>/dev/null; then
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
fi
# 立刻生效（容错）
eval "$(/opt/homebrew/bin/brew shellenv)" 2>/dev/null || true

# ---------- 2) 安装 oh-my-zsh 与插件 ----------
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo "安装 oh-my-zsh..."
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

ZSH_CUSTOM=${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
  echo "安装 zsh-autosuggestions..."
  git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
  echo "安装 zsh-syntax-highlighting..."
  git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# ---------- 3) 安装 fzf 并注入 key bindings ----------
if ! brew list fzf >/dev/null 2>&1; then
  brew install fzf
fi
"$(brew --prefix)"/opt/fzf/install --key-bindings --completion --no-update-rc --no-bash --no-fish >/dev/null 2>&1 || true

# ---------- 4) 安装 starship ----------
if ! brew list starship >/dev/null 2>&1; then
  brew install starship
fi

# ---------- 5) 写入配置文件 ----------
copy_if_diff() {
  local src="$1" dst="$2"
  if [ -f "$dst" ] && cmp -s "$src" "$dst"; then
    echo "保持不变 $dst"
  else
    cp "$src" "$dst"
    echo "已写入 $dst"
  fi
}

# 写 starship toml
copy_if_diff "$(pwd)/configs/starship-cursor.toml" "$HOME/.config/starship-cursor.toml"
copy_if_diff "$(pwd)/configs/starship-fancy.toml"  "$HOME/.config/starship-fancy.toml"

# 写 .zprofile（确保会 source .zshrc）
copy_if_diff "$(pwd)/configs/.zprofile" "$HOME/.zprofile"

# 写 .zshrc
copy_if_diff "$(pwd)/configs/.zshrc" "$HOME/.zshrc"

# ---------- 6) 设置默认 shell 为 zsh ----------
if [ "$SHELL" != "/bin/zsh" ]; then
  echo "切换默认 Shell 为 zsh（需要密码）..."
  chsh -s /bin/zsh || true
fi

# ---------- 7) 立即生效 ----------
set +e
source "$HOME/.zprofile" 2>/dev/null
source "$HOME/.zshrc" 2>/dev/null
set -e

echo ">> 部署完成 ✅ 重新打开一个终端窗口即可。"
echo "STARSHIP_CONFIG=$STARSHIP_CONFIG"
