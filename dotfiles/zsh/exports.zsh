#===============================================================================
#
#   BRIJESH-DEVAGENT: Environment Exports
#   
#   Environment variables for development productivity.
#   Includes Frappe/ERPNext, Node.js, Python, and system configurations.
#
#   Author: Brijesh-DevAgent
#   Version: 1.0.0
#
#===============================================================================

# ============================================================================
# EDITOR & VISUAL
# ============================================================================

# Default editor (change to nano if you prefer)
export EDITOR='vim'
export VISUAL='code --wait'
export GIT_EDITOR='vim'

# Less configuration
export LESS='-R -F -X'
export LESSHISTFILE='-'  # Disable less history

# Man pages colors
export LESS_TERMCAP_mb=$'\e[1;32m'
export LESS_TERMCAP_md=$'\e[1;32m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[01;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;4;31m'

# ============================================================================
# PATH CONFIGURATION
# ============================================================================

# Local bin directories
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/bin:$PATH"

# Rust/Cargo
export PATH="$HOME/.cargo/bin:$PATH"

# Go
export GOPATH="$HOME/go"
export PATH="$GOPATH/bin:$PATH"

# Ruby (rbenv)
if [ -d "$HOME/.rbenv" ]; then
    export PATH="$HOME/.rbenv/bin:$PATH"
    eval "$(rbenv init -)" 2>/dev/null
fi

# Java
if [ -d "/usr/lib/jvm/java-11-openjdk-amd64" ]; then
    export JAVA_HOME="/usr/lib/jvm/java-11-openjdk-amd64"
    export PATH="$JAVA_HOME/bin:$PATH"
fi

# ============================================================================
# NODE.JS CONFIGURATION
# ============================================================================

# Node.js memory settings (important for Frappe/large projects)
export NODE_OPTIONS="--max-old-space-size=4096"

# NPM settings
export NPM_CONFIG_LOGLEVEL='warn'
export NPM_CONFIG_FUND='false'
export NPM_CONFIG_AUDIT='false'

# Disable npm update notifier
export NO_UPDATE_NOTIFIER=1

# pnpm settings
export PNPM_HOME="$HOME/.local/share/pnpm"
export PATH="$PNPM_HOME:$PATH"

# ============================================================================
# PYTHON CONFIGURATION
# ============================================================================

# Python development flags
export PYTHONDONTWRITEBYTECODE=1     # Don't create .pyc files
export PYTHONUNBUFFERED=1             # Unbuffered output
export PYTHONFAULTHANDLER=1           # Enable faulthandler

# Pip settings
export PIP_DISABLE_PIP_VERSION_CHECK=1
export PIP_NO_CACHE_DIR=0

# Virtual environment settings
export VIRTUAL_ENV_DISABLE_PROMPT=1

# IPython settings
export IPYTHONDIR="$HOME/.config/ipython"

# ============================================================================
# FRAPPE / ERPNEXT CONFIGURATION
# ============================================================================

# Frappe development mode
export FRAPPE_DEV=1

# Enable developer mode (shows debug info)
export FRAPPE_DEBUG=0

# Bench settings
export BENCH_DEVELOPER=1

# Disable email sending during development
export FRAPPE_MAIL_DISABLE=0

# Redis socket (for local development)
# export FRAPPE_REDIS_SOCK="/var/run/redis/redis.sock"

# ============================================================================
# AWS CONFIGURATION
# ============================================================================

# Default AWS region
export AWS_DEFAULT_REGION="us-east-1"

# AWS pager (disable for scripting)
export AWS_PAGER=""

# AWS CLI auto-prompt
export AWS_CLI_AUTO_PROMPT="on-partial"

# SAM CLI telemetry
export SAM_CLI_TELEMETRY=0

# ============================================================================
# DOCKER CONFIGURATION
# ============================================================================

# Docker BuildKit for improved builds
export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1

# Docker default platform (for M1 Macs, change if needed)
# export DOCKER_DEFAULT_PLATFORM="linux/amd64"

# ============================================================================
# KUBERNETES CONFIGURATION
# ============================================================================

# Default kubeconfig
export KUBECONFIG="$HOME/.kube/config"

# Kubernetes editor
export KUBE_EDITOR='vim'

# ============================================================================
# TERRAFORM CONFIGURATION
# ============================================================================

# Enable Terraform plugin caching
export TF_PLUGIN_CACHE_DIR="$HOME/.terraform.d/plugin-cache"

# Disable Terraform upgrade check
export CHECKPOINT_DISABLE=1

# ============================================================================
# GIT CONFIGURATION
# ============================================================================

# GPG for signing
export GPG_TTY=$(tty)

# ============================================================================
# LOCALE & LANGUAGE
# ============================================================================

export LANG='en_US.UTF-8'
export LANGUAGE='en_US:en'
export LC_ALL='en_US.UTF-8'

# ============================================================================
# XDG DIRECTORIES
# ============================================================================

export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"

# ============================================================================
# DEVELOPMENT PORTS (Reference)
# ============================================================================

# Common development ports for reference:
# export FLASK_PORT=5000
# export DJANGO_PORT=8000
# export FRAPPE_PORT=8000
# export NODE_PORT=3000
# export REACT_PORT=3000
# export VUE_PORT=8080
# export NEXT_PORT=3000

# ============================================================================
# DATABASE CONNECTION STRINGS (Templates)
# ============================================================================

# PostgreSQL (example - set actual values in .zshrc.local)
# export DATABASE_URL="postgresql://user:password@localhost:5432/dbname"

# MariaDB/MySQL (example)
# export MYSQL_URL="mysql://user:password@localhost:3306/dbname"

# Redis (example)
# export REDIS_URL="redis://localhost:6379/0"

# MongoDB (example)
# export MONGODB_URL="mongodb://localhost:27017/dbname"

# ============================================================================
# WSL SPECIFIC
# ============================================================================

# Detect WSL and set specific configurations
if grep -qi microsoft /proc/version 2>/dev/null; then
    # WSL-specific settings
    
    # Use Windows browser for links
    export BROWSER='/mnt/c/Windows/System32/cmd.exe /c start'
    
    # X11 display for GUI apps (WSLg)
    export DISPLAY=:0
    
    # Improve file permissions in WSL
    if [ -n "$WSL_DISTRO_NAME" ]; then
        umask 022
    fi
    
    # Path to Windows home (optional, for cross-access)
    export WINHOME="/mnt/c/Users/$USER"
fi

# ============================================================================
# SECURITY
# ============================================================================

# Disable history for sensitive commands
export HISTIGNORE='*password*:*secret*:*token*:*key*:aws configure*'

# SSH agent socket
export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket" 2>/dev/null || true

# ============================================================================
# MISC
# ============================================================================

# Timezone (set your timezone)
export TZ='UTC'

# Homebrew (if using Linuxbrew)
if [ -d "/home/linuxbrew/.linuxbrew" ]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# Bat configuration (cat replacement)
export BAT_THEME="TwoDark"

# ripgrep configuration
export RIPGREP_CONFIG_PATH="$HOME/.config/ripgreprc"

# fd (find replacement)
export FD_IGNORE_FILE="$HOME/.config/fdignore"

# ============================================================================
# PROJECT-SPECIFIC (Template)
# ============================================================================

# BookingZone specific (if applicable)
# export BOOKINGZONE_ENV="development"
# export BOOKINGZONE_DEBUG=1

# Uncomment and modify for your projects:
# export PROJECT_ROOT="$HOME/projects/myproject"
# export PROJECT_ENV="development"

# ============================================================================
# LOCAL OVERRIDES MARKER
# ============================================================================

# Machine-specific exports should go in ~/.zshrc.local
# This file is sourced at the end of .zshrc if it exists
# Example: API keys, secrets, project-specific variables

