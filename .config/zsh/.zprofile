eval "$(/opt/homebrew/bin/brew shellenv zsh)"
export ZDOTDIR=$HOME/.config/zsh

# 1Password environment variables (refresh with `op-env-refresh`). Loaded here,
# not in .zshrc, so GUI apps that read the login environment (Claude) get them.
if [ -d "${HOME}/.config/op-env" ]; then
  set -a
  for _openv in "${HOME}"/.config/op-env/*.env(N); do
    source "$_openv"
  done
  unset _openv
  set +a
fi
