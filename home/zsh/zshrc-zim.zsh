# ==================== Zim 框架初始化 ====================
# 这个文件在 Zim 框架下使用
# 替代之前的 zshrc.zsh

# 模块及框架由 Nix 固定，首次启动不下载网络依赖。
ZIM_HOME="@zimHome@"
ZIM_CONFIG_FILE="@zimrc@"
zstyle ':zim' disable-version-check yes

if [[ ! -r ${ZIM_HOME}/init.zsh ]]; then
  source "@zimfw@" init -q
fi
if [[ -r ${ZIM_HOME}/init.zsh ]]; then
  source "${ZIM_HOME}/init.zsh"
else
  # 初始化失败仍提供基本补全；不依赖用户预先克隆 ~/zimfw。
  autoload -Uz compinit
  compinit
fi

# ==================== ZSH 选项设置 ====================
# EXTENDED_HISTORY、HIST_EXPIRE_DUPS_FIRST、HIST_IGNORE_DUPS、HIST_IGNORE_SPACE、SHARE_HISTORY
# 已由 home/zsh/default.nix 的 programs.zsh.history 统一生成。

# 自动切换目录（无需输入 cd 命令）
setopt AUTO_CD

# 搜索历史时不显示重复项
setopt HIST_FIND_NO_DUPS

# ==================== magicmace 主题自定义 ====================
# 自定义颜色（可选）
# export COLOR_ROOT=red        # root 用户提示符颜色
# export COLOR_USER=cyan       # 普通用户提示符颜色
# export COLOR_NORMAL=white    # 普通文本颜色
# export COLOR_ERROR=red       # 错误消息颜色

# ==================== 自动补全增强 ====================
# zsh-autosuggestions 插件配置（对齐 Catppuccin Mocha Overlay0，与语法高亮配色统一）
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#6c7086"

# ==================== 自定义函数 ====================

# mkcd - 创建目录并立即进入
mkcd() {
  mkdir -p "$1" && cd "$1"
}

# extract - 智能解压各种压缩文件
extract() {
  if [ -f "$1" ]; then
    case "$1" in
      *.tar.bz2)   tar xjf "$1"     ;;
      *.tar.gz)    tar xzf "$1"     ;;
      *.bz2)       bunzip2 "$1"     ;;
      *.rar)       unrar x "$1"     ;;
      *.gz)        gunzip "$1"      ;;
      *.tar)       tar xf "$1"      ;;
      *.tbz2)      tar xjf "$1"     ;;
      *.tgz)       tar xzf "$1"     ;;
      *.zip)       unzip "$1"       ;;
      *.Z)         uncompress "$1"  ;;
      *.7z)        7z x "$1"        ;;
      *)           echo "'$1' 无法解压，格式不支持" ;;
    esac
  else
    echo "'$1' 不是有效文件"
  fi
}

# fcd - 使用 fzf 模糊查找并进入目录
fcd() {
  local dir
  dir=$(fd --type d 2> /dev/null | fzf +m) && cd "$dir"
}

# fvim - 使用 fzf 模糊查找并编辑文件
fvim() {
  local file
  file=$(fd --type f 2> /dev/null | fzf +m) && nvim "$file"
}

# ==================== 本机环境变量覆盖 ====================
# 本机环境覆盖和 API 凭据从仓库外加载，不进入 Nix store。
# 此文件由用户自行创建，不由 Home Manager 管理。
if [[ -r "${ZDOTDIR:-$HOME/.config/zsh}/local.zsh" ]]; then
  source "${ZDOTDIR:-$HOME/.config/zsh}/local.zsh"
fi

# ==================== 交互工具集成（在 Zim 之后加载）====================
# 启用 zoxide（依赖 Zim completion 初始化完成的 compdef）
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# 启用 fzf 键位与补全（Ctrl+R 历史搜索、Ctrl+T 文件搜索、Alt+C 切目录）
# FZF_DEFAULT_OPTS / FZF_DEFAULT_COMMAND / FZF_CTRL_T_* 由 programs.fzf 导出。
if (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi

# ==================== 按键绑定 ====================
# 历史记录搜索（兼容普通模式与 terminfo 应用光标模式的上下箭头）
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
[[ -n "${terminfo[kcuu1]:-}" ]] && bindkey "${terminfo[kcuu1]}" history-substring-search-up
[[ -n "${terminfo[kcud1]:-}" ]] && bindkey "${terminfo[kcud1]}" history-substring-search-down

# Vim 模式下的历史搜索
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down

# ==================== 命令别名 ====================
# 快速查看文件（使用 bat）
alias preview="fzf --preview 'bat --color=always --style=numbers --line-range=:500 {}'"

# 快速查找文件内容（包含隐藏文件但排除 .git 目录）
alias rg="rg --smart-case --hidden --follow --glob '!.git'"

# 快速网络测试
alias ping="ping -c 5"
alias myip="curl -s https://api.ipify.org && echo"

# Git 增强别名
alias gst="git status"
alias gco="git checkout"
alias gcb="git checkout -b"
alias gaa="git add --all"
alias gcm="git commit -m"
alias gca="git commit --amend"
alias gpl="git pull"
alias gps="git push"
alias gpsf="git push --force-with-lease"
