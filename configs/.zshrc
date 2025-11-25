# ---------- 基础环境 ----------
export LANG=zh_CN.UTF-8
export LC_ALL=zh_CN.UTF-8

# Homebrew（兜底；登录 shell 已在 ~/.zprofile 设置）
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"

# 路径
export PATH="$HOME/.local/bin:$HOME/bin:$PATH"

# Node / Python / 包管理工具（存在则加载）
[ -s "$HOME/.nvm/nvm.sh" ] && . "$HOME/.nvm/nvm.sh"
command -v pnpm >/dev/null 2>&1 && export PNPM_HOME="$HOME/Library/pnpm" && export PATH="$PNPM_HOME:$PATH"
command -v pyenv >/dev/null 2>&1 && eval "$(pyenv init -)"

# ---------- oh-my-zsh ----------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""   # 禁用任何内置主题（避免与 Starship 冲突）
plugins=(git zsh-autosuggestions zsh-syntax-highlighting fzf colored-man-pages)
source $ZSH/oh-my-zsh.sh

# 插件微调
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
bindkey '^P' up-line-or-search
bindkey '^N' down-line-or-search

# 历史记录与行为
setopt AUTO_CD AUTO_MENU AUTO_PUSHD EXTENDED_GLOB
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY
HISTSIZE=200000; SAVEHIST=200000; HISTFILE=$HOME/.zsh_history

# 常用别名
alias ll='ls -alh'
alias la='ls -A'
alias gs='git status'
alias gl='git log --oneline --graph --decorate'

# fzf 兜底加载（brew 安装脚本已注入，这里保证可用）
[ -f "$(brew --prefix 2>/dev/null)/opt/fzf/shell/completion.zsh" ] && source "$(brew --prefix)/opt/fzf/shell/completion.zsh"
[ -f "$(brew --prefix 2>/dev/null)/opt/fzf/shell/key-bindings.zsh" ] && source "$(brew --prefix)/opt/fzf/shell/key-bindings.zsh"

# ---------- Starship：Cursor/VSCode 用简洁版；其他终端用花哨版 ----------
if [[ "$TERM_PROGRAM" == "vscode" || -n "$VSCODE_SHELL_INTEGRATION" ]]; then
  export STARSHIP_CONFIG="$HOME/.config/starship-cursor.toml"
else
  export STARSHIP_CONFIG="$HOME/.config/starship-fancy.toml"
fi

# 初始化 Starship（务必保持在文件末尾，避免被覆盖）
eval "$(starship init zsh)"
