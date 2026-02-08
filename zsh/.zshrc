# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"

plugins=(git)

source $ZSH/oh-my-zsh.sh

# Aliases
alias vrapida="cd ~/Development/Tagisen/vrapida-tech/vrapida-web/"

# Google Cloud SDK (conditional)
if [ -f "$HOME/google-cloud-sdk/path.zsh.inc" ]; then
  . "$HOME/google-cloud-sdk/path.zsh.inc"
fi
if [ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ]; then
  . "$HOME/google-cloud-sdk/completion.zsh.inc"
fi

export PATH="$HOME/.local/bin:$PATH"

# Turso (conditional)
[ -f "$HOME/.turso/env" ] && . "$HOME/.turso/env"

# Neovim
alias vim="nvim"
alias vi="nvim"
export EDITOR="nvim"
