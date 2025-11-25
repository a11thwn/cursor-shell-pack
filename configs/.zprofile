# Homebrew 环境（登录 shell）
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"

# 确保登录 shell 也加载 ~/.zshrc
if [ -f ~/.zshrc ]; then
  source ~/.zshrc
fi
