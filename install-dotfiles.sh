#!/bin/bash
#===============================================================================
#
#   BRIJESH-DEVAGENT: Dotfiles Installation Script
#   
#   Description:
#     Installs and symlinks all dotfiles for a production-ready development
#     environment with Zsh, Git, and optimized configurations.
#
#   Usage:
#     chmod +x install-dotfiles.sh
#     ./install-dotfiles.sh
#
#   Author: Brijesh-DevAgent
#   Version: 1.0.0
#
#===============================================================================

set -e

# ============================================================================
# CONFIGURATION
# ============================================================================

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Logging
log_step()    { echo -e "\n${CYAN}🔧 $1${NC}"; }
log_success() { echo -e "${GREEN}✅ $1${NC}"; }
log_warning() { echo -e "${YELLOW}⚠️  $1${NC}"; }
log_error()   { echo -e "${RED}❌ $1${NC}"; }
log_info()    { echo -e "${BLUE}ℹ️  $1${NC}"; }

# Directory where this script is located
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d_%H%M%S)"

# ============================================================================
# BANNER
# ============================================================================

echo -e "${MAGENTA}"
cat << 'EOF'
╔══════════════════════════════════════════════════════════════════════════════╗
║                    BRIJESH-DEVAGENT DOTFILES v1.0                            ║
║                  Installing Development Configurations                        ║
╚══════════════════════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

backup_file() {
    local file="$1"
    if [ -e "$file" ] || [ -L "$file" ]; then
        mkdir -p "$BACKUP_DIR"
        mv "$file" "$BACKUP_DIR/" 2>/dev/null || true
        log_info "Backed up: $file → $BACKUP_DIR/"
    fi
}

symlink_file() {
    local src="$1"
    local dest="$2"
    
    if [ ! -e "$src" ]; then
        log_warning "Source file not found: $src"
        return 1
    fi
    
    # Backup existing file
    backup_file "$dest"
    
    # Create parent directory if needed
    mkdir -p "$(dirname "$dest")"
    
    # Create symlink
    ln -sf "$src" "$dest"
    log_success "Linked: $dest → $src"
}

copy_file() {
    local src="$1"
    local dest="$2"
    
    if [ ! -e "$src" ]; then
        log_warning "Source file not found: $src"
        return 1
    fi
    
    # Backup existing file
    backup_file "$dest"
    
    # Create parent directory if needed
    mkdir -p "$(dirname "$dest")"
    
    # Copy file
    cp "$src" "$dest"
    log_success "Copied: $src → $dest"
}

# ============================================================================
# STEP 1: CREATE ZSH CONFIG DIRECTORY
# ============================================================================

log_step "STEP 1: Setting up Zsh configuration directory..."

mkdir -p "$HOME/.zsh"
log_success "Created ~/.zsh directory"

# ============================================================================
# STEP 2: INSTALL ZSH CONFIGURATION FILES
# ============================================================================

log_step "STEP 2: Installing Zsh configuration files..."

# Main .zshrc
symlink_file "$DOTFILES_DIR/dotfiles/.zshrc" "$HOME/.zshrc"

# Modular configs
symlink_file "$DOTFILES_DIR/dotfiles/zsh/aliases.zsh" "$HOME/.zsh/aliases.zsh"
symlink_file "$DOTFILES_DIR/dotfiles/zsh/functions.zsh" "$HOME/.zsh/functions.zsh"
symlink_file "$DOTFILES_DIR/dotfiles/zsh/exports.zsh" "$HOME/.zsh/exports.zsh"

# ============================================================================
# STEP 3: INSTALL GIT CONFIGURATION
# ============================================================================

log_step "STEP 3: Installing Git configuration..."

symlink_file "$DOTFILES_DIR/dotfiles/.gitconfig" "$HOME/.gitconfig"

# Create .gitconfig.local for machine-specific settings
if [ ! -f "$HOME/.gitconfig.local" ]; then
    cat > "$HOME/.gitconfig.local" << 'EOF'
# Machine-specific Git configuration
# This file is not tracked in version control

[user]
    # name = Your Name
    # email = your@email.com
    # signingkey = YOUR_GPG_KEY_ID

[credential]
    # helper = store
EOF
    log_success "Created ~/.gitconfig.local template"
fi

# ============================================================================
# STEP 4: INSTALL VS CODE SETTINGS
# ============================================================================

log_step "STEP 4: Installing VS Code settings..."

# Detect VS Code settings directory
if [ -d "$HOME/.config/Code/User" ]; then
    VSCODE_DIR="$HOME/.config/Code/User"
elif [ -d "$HOME/.vscode-server/data/Machine" ]; then
    VSCODE_DIR="$HOME/.vscode-server/data/Machine"
else
    # Create for future use
    VSCODE_DIR="$HOME/.config/Code/User"
    mkdir -p "$VSCODE_DIR"
fi

# Copy VS Code settings (don't symlink to avoid sync conflicts)
copy_file "$DOTFILES_DIR/dotfiles/vscode/settings.json" "$VSCODE_DIR/settings.json"

# Create extensions install script
log_info "VS Code extensions can be installed with: code --install-extension <ext-id>"

# ============================================================================
# STEP 5: INSTALL ADDITIONAL CONFIGS
# ============================================================================

log_step "STEP 5: Installing additional configuration files..."

# Create .inputrc for better readline
cat > "$HOME/.inputrc" << 'EOF'
# Readline configuration for better CLI experience

# Enable case-insensitive tab completion
set completion-ignore-case on

# Show all completions immediately instead of waiting for second tab
set show-all-if-ambiguous on

# Color completion by file type
set colored-stats on

# Append slash to directories
set mark-directories on
set mark-symlinked-directories on

# Up/down arrow history search
"\e[A": history-search-backward
"\e[B": history-search-forward

# Ctrl+Left/Right to move by word
"\e[1;5C": forward-word
"\e[1;5D": backward-word

# Show matching parentheses
set blink-matching-paren on

# Allow UTF-8
set input-meta on
set output-meta on
set convert-meta off
EOF
log_success "Created ~/.inputrc"

# Create .editorconfig
cat > "$HOME/.editorconfig" << 'EOF'
# EditorConfig global configuration
# https://editorconfig.org

root = true

[*]
charset = utf-8
end_of_line = lf
indent_style = space
indent_size = 2
insert_final_newline = true
trim_trailing_whitespace = true

[*.md]
trim_trailing_whitespace = false

[*.py]
indent_size = 4

[*.{yml,yaml}]
indent_size = 2

[Makefile]
indent_style = tab

[*.go]
indent_style = tab

[*.{sh,bash,zsh}]
indent_size = 4
EOF
log_success "Created ~/.editorconfig"

# ============================================================================
# STEP 6: CREATE LOCAL BIN
# ============================================================================

log_step "STEP 6: Setting up local bin directory..."

mkdir -p "$HOME/.local/bin"

# Add useful scripts
cat > "$HOME/.local/bin/mkcd" << 'EOF'
#!/bin/bash
# Create directory and cd into it
mkdir -p "$1" && cd "$1"
EOF
chmod +x "$HOME/.local/bin/mkcd"

cat > "$HOME/.local/bin/extract" << 'EOF'
#!/bin/bash
# Extract various archive formats
if [ -f "$1" ]; then
    case "$1" in
        *.tar.bz2)   tar xjf "$1"     ;;
        *.tar.gz)    tar xzf "$1"     ;;
        *.tar.xz)    tar xJf "$1"     ;;
        *.bz2)       bunzip2 "$1"     ;;
        *.rar)       unrar x "$1"     ;;
        *.gz)        gunzip "$1"      ;;
        *.tar)       tar xf "$1"      ;;
        *.tbz2)      tar xjf "$1"     ;;
        *.tgz)       tar xzf "$1"     ;;
        *.zip)       unzip "$1"       ;;
        *.Z)         uncompress "$1"  ;;
        *.7z)        7z x "$1"        ;;
        *)           echo "'$1' cannot be extracted" ;;
    esac
else
    echo "'$1' is not a valid file"
fi
EOF
chmod +x "$HOME/.local/bin/extract"

log_success "Local scripts installed"

# ============================================================================
# STEP 7: INSTALL TMUX CONFIG
# ============================================================================

log_step "STEP 7: Installing tmux configuration..."

cat > "$HOME/.tmux.conf" << 'EOF'
# Brijesh-DevAgent tmux configuration

# Change prefix to Ctrl+a
unbind C-b
set-option -g prefix C-a
bind-key C-a send-prefix

# Split panes with | and -
bind | split-window -h -c "#{pane_current_path}"
bind - split-window -v -c "#{pane_current_path}"
unbind '"'
unbind %

# Reload config
bind r source-file ~/.tmux.conf \; display-message "Config reloaded!"

# Switch panes with Alt+arrow
bind -n M-Left select-pane -L
bind -n M-Right select-pane -R
bind -n M-Up select-pane -U
bind -n M-Down select-pane -D

# Enable mouse mode
set -g mouse on

# Don't rename windows automatically
set-option -g allow-rename off

# Start window numbering at 1
set -g base-index 1
setw -g pane-base-index 1

# Renumber windows when one is closed
set -g renumber-windows on

# Increase scrollback buffer
set -g history-limit 50000

# Faster key repetition
set -s escape-time 0

# 256 colors
set -g default-terminal "screen-256color"
set -ga terminal-overrides ",*256col*:Tc"

# Status bar
set -g status-position bottom
set -g status-style 'bg=#333333 fg=#ffffff'
set -g status-left '#[fg=#00ff00][#S] '
set -g status-right '#[fg=#888888]%Y-%m-%d %H:%M '
set -g status-left-length 20

# Window status
setw -g window-status-current-style 'fg=#00ff00 bg=#444444 bold'
setw -g window-status-current-format ' #I:#W#F '
setw -g window-status-style 'fg=#888888 bg=#333333'
setw -g window-status-format ' #I:#W#F '
EOF
log_success "Created ~/.tmux.conf"

# ============================================================================
# COMPLETION
# ============================================================================

echo -e "${GREEN}"
cat << 'EOF'

╔══════════════════════════════════════════════════════════════════════════════╗
║                      DOTFILES INSTALLED SUCCESSFULLY! 🎉                     ║
╚══════════════════════════════════════════════════════════════════════════════╝

EOF
echo -e "${NC}"

if [ -d "$BACKUP_DIR" ]; then
    echo -e "${YELLOW}BACKUPS:${NC}"
    echo "  Previous dotfiles backed up to: $BACKUP_DIR"
    echo ""
fi

echo -e "${YELLOW}INSTALLED FILES:${NC}"
echo "  • ~/.zshrc              - Main Zsh config"
echo "  • ~/.zsh/aliases.zsh    - Command aliases"
echo "  • ~/.zsh/functions.zsh  - Shell functions"
echo "  • ~/.zsh/exports.zsh    - Environment exports"
echo "  • ~/.gitconfig          - Git configuration"
echo "  • ~/.tmux.conf          - Tmux configuration"
echo "  • ~/.inputrc            - Readline config"
echo "  • ~/.editorconfig       - Editor config"
echo ""
echo -e "${YELLOW}NEXT STEPS:${NC}"
echo ""
echo "1. Restart your terminal or run: source ~/.zshrc"
echo ""
echo "2. Configure Git credentials:"
echo "   Edit ~/.gitconfig.local with your name/email"
echo ""
echo "3. Install VS Code extensions:"
echo "   See: dotfiles/vscode/extensions.txt"
echo ""
echo -e "${CYAN}Happy Coding! 🚀${NC}"

