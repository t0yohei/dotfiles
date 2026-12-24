# 端末ごとの設定は ${ZDOTDIR:-$HOME}/.zshrc.local に置く。
typeset -U path fpath
export EDITOR="${EDITOR:-vim}"

# ログインシェルで設定済みの Homebrew を優先する。
if (( ! $+commands[brew] )); then
  if [[ -x /opt/homebrew/bin/brew ]]; then
    path=(/opt/homebrew/bin $path)
  elif [[ -x /usr/local/bin/brew ]]; then
    path=(/usr/local/bin $path)
  fi
fi

[[ -d /usr/local/bin ]] && path+=(/usr/local/bin)
[[ -d "$HOME/bin" ]] && path=("$HOME/bin" $path)
[[ -d "$HOME/.local/bin" ]] && path=("$HOME/.local/bin" $path)
[[ -d "$HOME/.rbenv/bin" ]] && path=("$HOME/.rbenv/bin" $path)
[[ -d "$HOME/.nodebrew/current/bin" ]] && path+=("$HOME/.nodebrew/current/bin")
[[ -d "$HOME/.docker/bin" ]] && path+=("$HOME/.docker/bin")
if [[ -d "${PNPM_HOME:-$HOME/Library/pnpm}" ]]; then
  export PNPM_HOME="${PNPM_HOME:-$HOME/Library/pnpm}"
  path=("$PNPM_HOME" $path)
fi

[[ -r "$HOME/.ghcup/env" ]] && source "$HOME/.ghcup/env"
[[ -r "$HOME/google-cloud-sdk/path.zsh.inc" ]] && source "$HOME/google-cloud-sdk/path.zsh.inc"

# 補完ディレクトリを先に登録し、compinit は一度だけ実行する。
[[ -d "$HOME/.docker/completions" ]] && fpath=("$HOME/.docker/completions" $fpath)
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  ZSH_THEME="${ZSH_THEME-cloud}"
  plugins=()
  ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH/custom}"
  if [[ -d "$ZSH_CUSTOM/plugins/zsh-completions/src" ]]; then
    fpath=("$ZSH_CUSTOM/plugins/zsh-completions/src" $fpath)
  fi
  for plugin in git brew gem cdd zsh-autosuggestions zsh-syntax-highlighting; do
    if [[ -r "$ZSH_CUSTOM/plugins/$plugin/$plugin.plugin.zsh" ||
          -r "$ZSH/plugins/$plugin/$plugin.plugin.zsh" ]]; then
      plugins+=("$plugin")
    fi
  done
  unset plugin
  source "$ZSH/oh-my-zsh.sh"
else
  autoload -Uz compinit
  compinit -i
fi

if (( ! $+functions[_zsh_autosuggest_start] )) &&
   [[ -r "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  source "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

(( $+commands[rbenv] )) && eval "$(rbenv init - zsh)"
(( $+commands[nodenv] )) && eval "$(nodenv init - zsh)"
(( $+commands[pyenv] )) && eval "$(pyenv init --path --no-rehash)"
(( $+commands[mise] )) && eval "$(mise activate zsh)"
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"
(( $+commands[uv] )) && eval "$(command uv generate-shell-completion zsh)"
[[ -r "$HOME/google-cloud-sdk/completion.zsh.inc" ]] && source "$HOME/google-cloud-sdk/completion.zsh.inc"
[[ -s "$HOME/.bun/_bun" ]] && source "$HOME/.bun/_bun"

# バージョン管理ツールの shim より Safe Chain 本体を優先する。
if [[ -r "$HOME/.safe-chain/scripts/init-posix.sh" ]]; then
  source "$HOME/.safe-chain/scripts/init-posix.sh"
  path=("$HOME/.safe-chain/bin" $path)
fi

# Git プロンプトに使う記号だけを表示する。
function ph() {
  local name description symbol
  for name description in \
    DIRTY '変更あり' UNTRACKED '未追跡' CLEAN '変更なし' \
    ADDED '追加' MODIFIED '変更' DELETED '削除' RENAMED '名前変更' \
    UNMERGED '未マージ' AHEAD '追跡先より先行'; do
    symbol="ZSH_THEME_GIT_PROMPT_$name"
    if [[ -n ${(P)symbol} ]]; then
      print -P -- "${(P)symbol}%f $description"
    fi
  done
}

autoload -Uz colors
colors
setopt print_eight_bit auto_cd no_beep no_list_beep auto_pushd correct

HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt share_history hist_ignore_dups hist_ignore_all_dups hist_ignore_space hist_reduce_blanks

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*' list-colors ''

alias so='source'
alias vz='vim "${ZDOTDIR:-$HOME}/.zshrc"'
alias la='ls -a'
alias ll='ls -l'
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
alias mkdir='mkdir -p'

alias pull='git pull'
alias push='git push'
alias st='git status'
alias stt='git status -uno'
alias gclone='git clone'

if [[ -r "${ZDOTDIR:-$HOME}/.zshrc.local" ]]; then
  source "${ZDOTDIR:-$HOME}/.zshrc.local"
fi
