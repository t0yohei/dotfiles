brew "git"
brew "gh"
brew "jq"
brew "mise"
brew "direnv"
brew "awscli"
brew "go"
brew "uv"
brew "rtk"

if OS.mac?
  cask "iterm2" unless File.directory?("/Applications/iTerm.app") || File.directory?(File.expand_path("~/Applications/iTerm.app"))
  cask "docker-desktop" unless File.directory?("/Applications/Docker.app") || File.directory?(File.expand_path("~/Applications/Docker.app"))
  cask "1password-cli"
end
