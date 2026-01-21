#===============================================================================
#
#   BRIJESH-DEVAGENT: Zsh Configuration
#   
#   Optimized for Frappe/ERPNext development with full productivity features.
#   Modular design - aliases, functions, and exports are in separate files.
#
#   Author: Brijesh-DevAgent
#   Version: 1.0.0
#
#===============================================================================

# ============================================================================
# POWERLEVEL10K INSTANT PROMPT (MUST BE AT TOP)
# ============================================================================

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ============================================================================
# OH-MY-ZSH CONFIGURATION
# ============================================================================

# Path to oh-my-zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Theme - using Powerlevel10k if available, otherwise robbyrussell
if [[ -d "$ZSH/custom/themes/powerlevel10k" ]]; then
    ZSH_THEME="powerlevel10k/powerlevel10k"
else
    ZSH_THEME="robbyrussell"
fi

# Plugins - ordered by importance
plugins=(
    git                       # Git aliases and functions
    docker                    # Docker completion
    docker-compose            # Docker Compose completion
    kubectl                   # Kubernetes completion
    helm                      # Helm completion
    terraform                 # Terraform completion
    aws                       # AWS CLI completion
    pip                       # Python pip completion
    npm                       # npm completion
    yarn                      # Yarn completion
    node                      # Node aliases
    python                    # Python aliases
    pyenv                     # Pyenv integration
    nvm                       # NVM integration
    ssh-agent                 # SSH agent management
    gpg-agent                 # GPG agent management
    sudo                      # Press ESC twice to add sudo
    history                   # History search
    colored-man-pages         # Colorized man pages
    extract                   # Extract archives easily
    z                         # Jump to directories
    fzf                       # Fuzzy finder integration
    zsh-autosuggestions       # Fish-like suggestions
    zsh-syntax-highlighting   # Syntax highlighting
    zsh-completions           # Additional completions
)

# Load Oh-My-Zsh
source "$ZSH/oh-my-zsh.sh"

# ============================================================================
# HISTORY CONFIGURATION
# ============================================================================

HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000

# History options
setopt EXTENDED_HISTORY          # Write timestamp to history
setopt HIST_EXPIRE_DUPS_FIRST    # Expire duplicates first
setopt HIST_IGNORE_DUPS          # Do not record duplicates
setopt HIST_IGNORE_ALL_DUPS      # Delete old duplicate
setopt HIST_FIND_NO_DUPS         # No duplicates in search
setopt HIST_IGNORE_SPACE         # Ignore commands starting with space
setopt HIST_SAVE_NO_DUPS         # No duplicates in history file
setopt SHARE_HISTORY             # Share history between sessions
setopt INC_APPEND_HISTORY        # Add commands immediately
setopt HIST_VERIFY               # Show command before executing from history

# ============================================================================
# COMPLETION CONFIGURATION
# ============================================================================

# Case-insensitive completion
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# Menu selection
zstyle ':completion:*' menu select

# Colored completion
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# Completion caching
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path ~/.zsh/cache

# Group completions
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%B%d%b'

# ============================================================================
# PYENV CONFIGURATION
# ============================================================================

export PYENV_ROOT="$HOME/.pyenv"
if [[ -d "$PYENV_ROOT" ]]; then
    export PATH="$PYENV_ROOT/bin:$PATH"
    eval "$(pyenv init -)"
    eval "$(pyenv virtualenv-init -)" 2>/dev/null || true
fi

# ============================================================================
# NVM CONFIGURATION
# ============================================================================

export NVM_DIR="$HOME/.nvm"
[[ -s "$NVM_DIR/nvm.sh" ]] && \. "$NVM_DIR/nvm.sh"
[[ -s "$NVM_DIR/bash_completion" ]] && \. "$NVM_DIR/bash_completion"

# Auto-switch Node version based on .nvmrc
autoload -U add-zsh-hook
load-nvmrc() {
    local nvmrc_path
    nvmrc_path="$(nvm_find_nvmrc 2>/dev/null)"
    
    if [[ -n "$nvmrc_path" ]]; then
        local nvmrc_node_version
        nvmrc_node_version=$(nvm version "$(cat "${nvmrc_path}")" 2>/dev/null)
        
        if [[ "$nvmrc_node_version" = "N/A" ]]; then
            nvm install 2>/dev/null
        elif [[ "$nvmrc_node_version" != "$(nvm version 2>/dev/null)" ]]; then
            nvm use 2>/dev/null
        fi
    elif [[ -n "$(nvm version default 2>/dev/null)" ]] && [[ "$(nvm version 2>/dev/null)" != "$(nvm version default 2>/dev/null)" ]]; then
        nvm use default 2>/dev/null
    fi
}
add-zsh-hook chpwd load-nvmrc
load-nvmrc 2>/dev/null

# ============================================================================
# DIRENV INTEGRATION
# ============================================================================

if command -v direnv &> /dev/null; then
    eval "$(direnv hook zsh)"
fi

# ============================================================================
# FZF CONFIGURATION
# ============================================================================

[[ -f ~/.fzf.zsh ]] && source ~/.fzf.zsh

# FZF default options
export FZF_DEFAULT_OPTS='
    --height 40%
    --layout=reverse
    --border
    --inline-info
    --color=fg:#c0caf5,bg:#1a1b26,hl:#bb9af7
    --color=fg+:#c0caf5,bg+:#292e42,hl+:#7dcfff
    --color=info:#7aa2f7,prompt:#7dcfff,pointer:#7dcfff
    --color=marker:#9ece6a,spinner:#9ece6a,header:#9ece6a
'

# Use fd for FZF if available
if command -v fdfind &> /dev/null; then
    export FZF_DEFAULT_COMMAND='fdfind --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
elif command -v fd &> /dev/null; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi

# ============================================================================
# LOAD MODULAR CONFIGS
# ============================================================================

# Load exports (environment variables)
[[ -f ~/.zsh/exports.zsh ]] && source ~/.zsh/exports.zsh

# Load aliases
[[ -f ~/.zsh/aliases.zsh ]] && source ~/.zsh/aliases.zsh

# Load functions
[[ -f ~/.zsh/functions.zsh ]] && source ~/.zsh/functions.zsh

# Load local overrides (machine-specific, not tracked)
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# ============================================================================
# KEY BINDINGS
# ============================================================================

# Use vim keys in tab complete menu
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'l' vi-forward-char
bindkey -M menuselect 'j' vi-down-line-or-history

# Better history search
bindkey '^[[A' history-substring-search-up 2>/dev/null || true
bindkey '^[[B' history-substring-search-down 2>/dev/null || true

# Ctrl+Left/Right to move by word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# Home/End keys
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line

# Delete key
bindkey '^[[3~' delete-char

# ============================================================================
# POWERLEVEL10K CONFIG
# ============================================================================

# Load Powerlevel10k config if it exists
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# ============================================================================
# STARTUP MESSAGE
# ============================================================================

# Show a welcome message (optional, comment out if you prefer silence)
if [[ -t 1 ]] && [[ -z "$POWERLEVEL9K_INSTANT_PROMPT" ]]; then
    echo "🚀 $(hostname) | $(date '+%Y-%m-%d %H:%M') | $(python3 --version 2>/dev/null || echo 'Python N/A') | Node $(node --version 2>/dev/null || echo 'N/A')"
fi
