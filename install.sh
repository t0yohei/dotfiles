#!/bin/bash
set -eu

root=$(cd "$(dirname "$0")" && pwd -P)
config_home=${XDG_CONFIG_HOME:-"$HOME/.config"}
git_config="$config_home/git/config"
mise_dir=${MISE_CONFIG_DIR:-"$config_home/mise"}
zsh_dir=${ZSH:-"$HOME/.oh-my-zsh"}
plugins_dir=${ZSH_CUSTOM:-"$zsh_dir/custom"}/plugins

# Keep existing files, directories and dangling symlinks intact.
exists() { [[ -e "$1" || -L "$1" ]]; }

link_config() {
  local src="$root/$1" dest="$2"
  if exists "$dest"; then
    if [[ ! "$src" -ef "$dest" ]]; then
      printf 'Skipped existing config: %s\n' "$dest"
    fi
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  printf 'Linked %s\n' "$dest"
}

clone_if_missing() {
  if ! exists "$2"; then
    git clone --depth 1 "https://github.com/$1.git" "$2"
  fi
}

if ! command -v brew >/dev/null; then
  echo 'Install Homebrew and add brew to PATH first: https://brew.sh/' >&2
  exit 1
fi
if command -v op >/dev/null; then
  export HOMEBREW_BUNDLE_CASK_SKIP="${HOMEBREW_BUNDLE_CASK_SKIP:-} 1password-cli"
fi
brew bundle install --file="$root/Brewfile" --no-upgrade

clone_if_missing ohmyzsh/ohmyzsh "$zsh_dir"
if [[ -r "$zsh_dir/oh-my-zsh.sh" ]]; then
  for plugin in zsh-autosuggestions zsh-completions zsh-syntax-highlighting; do
    clone_if_missing "zsh-users/$plugin" "$plugins_dir/$plugin"
  done
fi

link_config .zshrc "${ZDOTDIR:-$HOME}/.zshrc"

# Git writes to the XDG config if ~/.gitconfig is missing or unreadable.
if ! exists "$git_config" || [[ "$root/.gitconfig" -ef "$git_config" ]]; then
  if ! exists "$HOME/.gitconfig"; then
    touch "$HOME/.gitconfig"
  elif [[ ! -f "$HOME/.gitconfig" || ! -r "$HOME/.gitconfig" || "$HOME/.gitconfig" -ef "$root/.gitconfig" ]]; then
    echo 'Check ~/.gitconfig: use a readable file separate from the shared config.' >&2
    exit 1
  fi
fi
link_config .gitconfig "$git_config"
link_config .config/git/ignore "$config_home/git/ignore"

link_config .config/mise/config.toml "$mise_dir/config.toml"
if [[ "$root/.config/mise/config.toml" -ef "$mise_dir/config.toml" ]]; then
  mise --cd "$HOME" install bun
fi
