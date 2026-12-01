# brew paths (must come first so starship/fnm are on PATH)
if [[ -f "/opt/homebrew/bin/brew" ]] then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# user-installed binaries (e.g. plannotator)
export PATH="$HOME/.local/bin:$PATH"

# balw from any directory
export PATH="$HOME/dev/bin:$PATH"

eval "$(starship init zsh)"
eval "$(fnm env --use-on-cd)"

# Set the directory we want to store zinit and plugins
ZINIT_HOME="${HOME}/dev/zinit/zinit.git"

# Download zinit, if it does not exist
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Load zinit and plugins
source "${ZINIT_HOME}/zinit.zsh"
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions

# Load completions
setopt globdots # match hidden files/dirs
fpath=("$HOME/.docker/completions" $fpath) # Docker CLI completions
autoload -Uz compinit && compinit

#Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# Aliases
alias ls='ls --color'
alias ll='ls -la --color'
alias c="clear"
alias pwdc='printf "%s" $(pwd) | pbcopy'

# Opencode
export OPENCODE_CONFIG_CONTENT='{"$schema": "https://opencode.ai/config.json","share": "disabled", "enabled_providers": ["google-vertex", "google-vertex-anthropic", "github-copilot"]}'