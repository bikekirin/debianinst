# プロンプト
PROMPT='%F{cyan}%n@%m%f %F{yellow}%~%f %# '

# コマンド履歴
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt HIST_IGNORE_DUPS
setopt SHARE_HISTORY

# Tab補完を有効化
autoload -Uz compinit
compinit

# emacs風のキー操作（Ctrl+A / Ctrl+E など）
bindkey -e


source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
eval "$(zoxide init zsh)"


# Added by Antigravity CLI installer
export PATH="/home/hito/.local/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
