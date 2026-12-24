# dotfiles

macOS向けのzsh、Git、miseの共通設定です。初回はHomebrewで開発ツールを入れ、各設定ファイルにシンボリックリンクを作成します。

## 新しいMacで使う

[Homebrew](https://brew.sh/ja/) を導入し、`brew --version` と `git --version` が通ることを確認します。貸与端末では会社の利用ルールに従い、このリポジトリを読めるアカウントで認証してください。

```sh
git clone https://github.com/t0yohei/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

`Brewfile` と `install.sh` の内容を確認してから実行します。リンク先になるので、セットアップ後も `~/dotfiles` は残してください。

```sh
./install.sh
```

1. `brew bundle install --no-upgrade` で共通のCLIを導入します。macOSではiTerm2、Docker Desktop、1Password CLIも対象です。`/Applications` と `~/Applications` にあるiTermとDocker、PATHにある `op` はスキップします。
2. Oh My Zshと、zsh-autosuggestions、zsh-completions、zsh-syntax-highlightingを取得します。すでにあるディレクトリは更新しません。
3. 下表の設定をリンクします。miseの共通設定をリンクできた場合は `mise install bun` でBunを導入します。

| リポジトリ内のファイル | 既定のリンク先 |
| --- | --- |
| `.zshrc` | `~/.zshrc` |
| `.gitconfig` | `~/.config/git/config` |
| `.config/git/ignore` | `~/.config/git/ignore` |
| `.config/mise/config.toml` | `~/.config/mise/config.toml` |

`ZDOTDIR`、`XDG_CONFIG_HOME`、`MISE_CONFIG_DIR` を指定している場合は、その設定に合わせてリンクを作成します。

## 既存の設定がある場合

`Skipped existing config` と表示されたファイルやリンクはそのまま残ります。以前の手順で `.zshrc` をコピーした場合は、次のコマンドで差分を確認します。

```sh
diff -u "${ZDOTDIR:-$HOME}/.zshrc" ~/dotfiles/.zshrc
```

リンクに切り替える場合は、端末固有の設定を `.zshrc.local` に移し、元のファイルをリポジトリの外に退避してから `./install.sh` を再実行してください。既存のGitやmiseの設定も、差分を確認してから切り替えます。

## 端末ごとの設定

リンク先を編集するとリポジトリにも変更が反映されます。個人情報や業務用の設定は次のローカルファイルに置き、認証情報はコミットしないでください。

### zsh

`.zshrc` と同じディレクトリの `.zshrc.local` を最後に読み込みます。

```zsh
# ~/.zshrc.local の例
export EDITOR=nano
alias ll='ls -lah'
```

### Git

共通のGit設定をリンクすると `~/.gitconfig.local` を読み込みます。既存のGit設定を残してリンクを見送った場合は、既存の設定方法を使ってください。次の例では名前とメールアドレスを自分のものに置き換えてください。

```sh
git config --file "$HOME/.gitconfig.local" user.name "Your Name"
git config --file "$HOME/.gitconfig.local" user.email "you@example.com"
```

[Gitの設定の読み込み順](https://git-scm.com/docs/git-config#FILES)により、`~/.gitconfig` の同じ項目が優先されます。共通設定を使う場合に限り、`~/.gitconfig` がなければ空のファイルを作ります。`git config --global` の書き込み先になるので、削除しないでください。リンク切れでインストールが止まった場合は、リンク先を確認してから再実行してください。

## 動作確認

新しいターミナルを開き、次のコマンドでzshとGitのエイリアス、Gitのユーザー名の取得元、Bunのバージョンを確認します。

```sh
alias st
git config --get alias.st
git config --show-origin --get user.name
mise current bun
```

## zshの読み込み順

- Oh My Zshは `$ZSH` または `~/.oh-my-zsh` から読み込みます。標準のテーマは `cloud` です。以前のテーマを使う場合は、起動前に `~/.zshenv` などで `ZSH_THEME=wedisagree` を設定します。`ph` でテーマのGit記号を確認できます。
- zsh-completionsは `$ZSH_CUSTOM/plugins/zsh-completions/src` を補完の検索先に追加します。`ZSH_CUSTOM` の既定値は `$ZSH/custom` です。zsh-autosuggestionsとzsh-syntax-highlightingも、導入済みなら読み込みます。
- mise、direnv、uv、rbenv、nodenv、pyenvはPATHにあるものを初期化します。DockerはPATHから探すため、Docker Desktopの実行ファイルを直接指定する必要はありません。
- Safe Chainは `~/.safe-chain/scripts/init-posix.sh` があれば読み込みます。
