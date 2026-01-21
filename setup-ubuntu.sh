#!/bin/bash
#===============================================================================
#
#   BRIJESH-DEVAGENT: Ubuntu/WSL2 Developer Environment Setup
#   
#   Description:
#     Production-ready setup for Ubuntu (WSL2 or native) with:
#     - All essential development packages
#     - Docker, Redis, PostgreSQL, MariaDB, MongoDB
#     - Node.js (via nvm), Python (via pyenv), Java
#     - Frappe/ERPNext development workflow
#     - Zsh + Oh-My-Zsh + Plugins
#     - AWS, Kubernetes, Terraform tools
#
#   Usage:
#     chmod +x setup-ubuntu.sh
#     ./setup-ubuntu.sh
#
#   Author: Brijesh-DevAgent
#   Version: 1.0.0
#
#===============================================================================

set -e  # Exit on error

# ============================================================================
# CONFIGURATION
# ============================================================================

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Logging helpers
log_step()    { echo -e "\n${CYAN}🔧 $1${NC}"; }
log_success() { echo -e "${GREEN}✅ $1${NC}"; }
log_warning() { echo -e "${YELLOW}⚠️  $1${NC}"; }
log_error()   { echo -e "${RED}❌ $1${NC}"; }
log_info()    { echo -e "${BLUE}ℹ️  $1${NC}"; }

# Version configuration
NODE_VERSION="20"         # LTS version
PYTHON_VERSION="3.12"     # Latest stable
JAVA_VERSION="11"         # For Frappe compatibility

# Detect environment
IS_WSL=false
if grep -qi microsoft /proc/version 2>/dev/null; then
    IS_WSL=true
fi

# ============================================================================
# BANNER
# ============================================================================

echo -e "${MAGENTA}"
cat << 'EOF'
╔══════════════════════════════════════════════════════════════════════════════╗
║                    BRIJESH-DEVAGENT UBUNTU SETUP v1.0                        ║
║                  Production-Ready Developer Environment                       ║
╚══════════════════════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

if [ "$IS_WSL" = true ]; then
    log_info "Detected WSL2 environment"
else
    log_info "Detected native Ubuntu environment"
fi

# ============================================================================
# PRE-FLIGHT CHECKS
# ============================================================================

log_step "Running pre-flight checks..."

# Check if running as non-root
if [ "$EUID" -eq 0 ]; then
    log_error "Please run this script as a regular user, not root!"
    log_info "The script will use sudo when needed"
    exit 1
fi

# Check Ubuntu version
if [ -f /etc/os-release ]; then
    . /etc/os-release
    log_success "Running on: $PRETTY_NAME"
else
    log_warning "Could not detect OS version"
fi

# ============================================================================
# STEP 1: SYSTEM UPDATE
# ============================================================================

log_step "STEP 1: Updating system packages..."

sudo apt-get update
sudo apt-get upgrade -y
sudo apt-get dist-upgrade -y
sudo apt-get autoremove -y

log_success "System packages updated"

# ============================================================================
# STEP 2: INSTALL ESSENTIAL PACKAGES
# ============================================================================

log_step "STEP 2: Installing essential system packages..."

ESSENTIAL_PACKAGES=(
    # Build essentials
    build-essential
    cmake
    make
    gcc
    g++
    pkg-config
    
    # Version control
    git
    git-lfs
    
    # Network tools
    curl
    wget
    net-tools
    dnsutils
    iputils-ping
    traceroute
    nmap
    
    # File utilities
    zip
    unzip
    tar
    gzip
    bzip2
    xz-utils
    p7zip-full
    jq
    yq
    
    # Text processing
    vim
    nano
    tree
    htop
    ncdu
    ripgrep
    fd-find
    fzf
    bat
    
    # Development libraries
    libssl-dev
    libffi-dev
    libreadline-dev
    libbz2-dev
    libsqlite3-dev
    libncursesw5-dev
    libxml2-dev
    libxslt1-dev
    zlib1g-dev
    liblzma-dev
    libgdbm-dev
    tk-dev
    
    # Image/graphics libraries (for wkhtmltopdf, etc.)
    libxrender1
    libxext6
    xfonts-75dpi
    xfonts-base
    fontconfig
    
    # Compression/archive
    software-properties-common
    apt-transport-https
    ca-certificates
    gnupg
    lsb-release
    
    # Misc utilities
    tmux
    screen
    rsync
    ssh
    sshpass
    expect
    pv
    
    # Clipboard (for WSL)
    xclip
    xsel
)

log_info "Installing ${#ESSENTIAL_PACKAGES[@]} essential packages..."
sudo apt-get install -y "${ESSENTIAL_PACKAGES[@]}" || log_warning "Some packages may not be available"
log_success "Essential packages installed"

# Install eza (modern replacement for exa/ls)
if ! command -v eza &> /dev/null; then
    log_info "Installing eza (modern ls replacement)..."
    sudo mkdir -p /etc/apt/keyrings
    wget -qO- https://raw.githubusercontent.com/eza-community/eza/main/deb.asc | sudo gpg --dearmor -o /etc/apt/keyrings/gierens.gpg 2>/dev/null || true
    echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" | sudo tee /etc/apt/sources.list.d/gierens.list > /dev/null
    sudo chmod 644 /etc/apt/keyrings/gierens.gpg /etc/apt/sources.list.d/gierens.list 2>/dev/null || true
    sudo apt-get update
    sudo apt-get install -y eza || log_warning "eza installation failed - using fallback ls aliases"
fi

# ============================================================================
# STEP 3: INSTALL ZSH AND OH-MY-ZSH
# ============================================================================

log_step "STEP 3: Installing Zsh and Oh-My-Zsh..."

# Install Zsh
sudo apt-get install -y zsh

# Install Oh-My-Zsh (non-interactive)
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    log_info "Installing Oh-My-Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    log_success "Oh-My-Zsh installed"
else
    log_success "Oh-My-Zsh already installed"
fi

# Install Zsh plugins
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# zsh-autosuggestions
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
    log_success "zsh-autosuggestions installed"
fi

# zsh-syntax-highlighting
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
    log_success "zsh-syntax-highlighting installed"
fi

# zsh-completions
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-completions" ]; then
    git clone https://github.com/zsh-users/zsh-completions "$ZSH_CUSTOM/plugins/zsh-completions"
    log_success "zsh-completions installed"
fi

# Powerlevel10k theme (optional, popular choice)
if [ ! -d "$ZSH_CUSTOM/themes/powerlevel10k" ]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"
    log_success "Powerlevel10k theme installed"
fi

# Set Zsh as default shell
if [ "$SHELL" != "$(which zsh)" ]; then
    log_info "Setting Zsh as default shell..."
    sudo chsh -s "$(which zsh)" "$USER"
    log_success "Zsh set as default shell (restart terminal to use)"
fi

# ============================================================================
# STEP 4: INSTALL PYTHON (via pyenv)
# ============================================================================

log_step "STEP 4: Installing Python via pyenv..."

# Install pyenv dependencies
sudo apt-get install -y \
    libbz2-dev \
    libncursesw5-dev \
    libffi-dev \
    libreadline-dev \
    libsqlite3-dev \
    libssl-dev \
    liblzma-dev \
    zlib1g-dev

# Install pyenv
if [ ! -d "$HOME/.pyenv" ]; then
    curl https://pyenv.run | bash
    log_success "pyenv installed"
else
    log_success "pyenv already installed"
fi

# Setup pyenv in current session
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"

# Install Python
if ! pyenv versions | grep -q "$PYTHON_VERSION"; then
    log_info "Installing Python $PYTHON_VERSION..."
    pyenv install "$PYTHON_VERSION"
    pyenv global "$PYTHON_VERSION"
    log_success "Python $PYTHON_VERSION installed and set as global"
else
    log_success "Python $PYTHON_VERSION already installed"
fi

# Install Python global packages
log_info "Installing Python global packages..."
pip install --upgrade pip
pip install --upgrade \
    pipx \
    virtualenv \
    poetry \
    uv \
    ruff \
    black \
    isort \
    mypy \
    pytest \
    pytest-cov \
    httpie \
    awscli \
    boto3 \
    frappe-bench \
    gunicorn \
    uvicorn \
    redis \
    selenium \
    playwright

# Install pipx tools
pipx ensurepath
pipx install cookiecutter
pipx install pre-commit
pipx install ansible-core

log_success "Python packages installed"

# ============================================================================
# STEP 5: INSTALL NODE.JS (via nvm)
# ============================================================================

log_step "STEP 5: Installing Node.js via nvm..."

# Install nvm
if [ ! -d "$HOME/.nvm" ]; then
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
    log_success "nvm installed"
else
    log_success "nvm already installed"
fi

# Load nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# Install Node.js
if ! nvm list | grep -q "v$NODE_VERSION"; then
    log_info "Installing Node.js $NODE_VERSION..."
    nvm install "$NODE_VERSION"
    nvm alias default "$NODE_VERSION"
    log_success "Node.js $NODE_VERSION installed"
else
    log_success "Node.js $NODE_VERSION already installed"
fi

# Enable corepack (for yarn/pnpm)
corepack enable

# Install global npm packages
log_info "Installing global npm packages..."
npm install -g \
    npm@latest \
    pnpm \
    yarn \
    typescript \
    ts-node \
    @types/node \
    eslint \
    prettier \
    nodemon \
    pm2 \
    serve \
    http-server \
    vercel \
    serverless \
    aws-cdk \
    @nestjs/cli \
    @angular/cli \
    create-react-app \
    create-next-app \
    vue@latest

log_success "Node.js packages installed"

# ============================================================================
# STEP 6: INSTALL JAVA
# ============================================================================

log_step "STEP 6: Installing Java $JAVA_VERSION..."

sudo apt-get install -y "openjdk-${JAVA_VERSION}-jdk" "openjdk-${JAVA_VERSION}-jre"
log_success "Java $JAVA_VERSION installed"

# Verify Java installation
java -version 2>&1 | head -1

# ============================================================================
# STEP 7: INSTALL DOCKER
# ============================================================================

log_step "STEP 7: Installing Docker..."

if [ "$IS_WSL" = true ]; then
    log_info "WSL detected - Docker should be managed via Docker Desktop on Windows"
    log_info "Ensure Docker Desktop WSL2 integration is enabled"
    
    # Still install docker CLI for convenience
    if ! command -v docker &> /dev/null; then
        # Add Docker's official GPG key
        sudo install -m 0755 -d /etc/apt/keyrings
        curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
        sudo chmod a+r /etc/apt/keyrings/docker.gpg
        
        # Add Docker repository
        echo \
            "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
            $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
            sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
        
        sudo apt-get update
        sudo apt-get install -y docker-ce-cli docker-compose-plugin
        log_success "Docker CLI installed (use Docker Desktop for daemon)"
    fi
else
    # Native Ubuntu - install Docker fully
    if ! command -v docker &> /dev/null; then
        # Remove old versions
        sudo apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true
        
        # Add Docker's official GPG key
        sudo install -m 0755 -d /etc/apt/keyrings
        curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
        sudo chmod a+r /etc/apt/keyrings/docker.gpg
        
        # Add Docker repository
        echo \
            "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
            $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
            sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
        
        sudo apt-get update
        sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
        
        # Add user to docker group
        sudo usermod -aG docker "$USER"
        
        # Enable and start Docker
        sudo systemctl enable docker
        sudo systemctl start docker
        
        log_success "Docker installed and configured"
    else
        log_success "Docker already installed"
    fi
fi

# Install Docker Compose standalone (backup for older scripts)
if ! command -v docker-compose &> /dev/null; then
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
    log_success "Docker Compose standalone installed"
fi

# ============================================================================
# STEP 8: INSTALL DATABASES
# ============================================================================

log_step "STEP 8: Installing Database Servers..."

# MariaDB (for Frappe)
log_info "Installing MariaDB..."
sudo apt-get install -y mariadb-server mariadb-client libmariadb-dev

# Redis
log_info "Installing Redis..."
sudo apt-get install -y redis-server redis-tools

# PostgreSQL
log_info "Installing PostgreSQL..."
sudo apt-get install -y postgresql postgresql-contrib libpq-dev

# MongoDB (optional, add repository first)
log_info "Installing MongoDB..."
if ! command -v mongod &> /dev/null; then
    curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc | \
        sudo gpg --dearmor -o /usr/share/keyrings/mongodb-server-7.0.gpg
    
    echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/ubuntu $(lsb_release -cs)/mongodb-org/7.0 multiverse" | \
        sudo tee /etc/apt/sources.list.d/mongodb-org-7.0.list
    
    sudo apt-get update
    sudo apt-get install -y mongodb-org || log_warning "MongoDB installation failed (may not be available for this Ubuntu version)"
fi

# Start services (if not WSL)
if [ "$IS_WSL" = false ]; then
    sudo systemctl enable mariadb redis-server postgresql
    sudo systemctl start mariadb redis-server postgresql
fi

log_success "Database servers installed"

# ============================================================================
# STEP 9: INSTALL NGINX AND CERTBOT
# ============================================================================

log_step "STEP 9: Installing Nginx and Certbot..."

sudo apt-get install -y nginx certbot python3-certbot-nginx

if [ "$IS_WSL" = false ]; then
    sudo systemctl enable nginx
    sudo systemctl start nginx
fi

log_success "Nginx and Certbot installed"

# ============================================================================
# STEP 10: INSTALL CLOUD & KUBERNETES TOOLS
# ============================================================================

log_step "STEP 10: Installing Cloud & Kubernetes Tools..."

# kubectl
if ! command -v kubectl &> /dev/null; then
    curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
    sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
    rm kubectl
    log_success "kubectl installed"
fi

# Helm
if ! command -v helm &> /dev/null; then
    curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
    log_success "Helm installed"
fi

# Terraform
if ! command -v terraform &> /dev/null; then
    sudo apt-get install -y gnupg software-properties-common
    wget -O- https://apt.releases.hashicorp.com/gpg | \
        gpg --dearmor | \
        sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null
    echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | \
        sudo tee /etc/apt/sources.list.d/hashicorp.list
    sudo apt-get update
    sudo apt-get install -y terraform
    log_success "Terraform installed"
fi

# AWS CLI v2 (if not installed via pip)
if ! command -v aws &> /dev/null; then
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "/tmp/awscliv2.zip"
    unzip -q /tmp/awscliv2.zip -d /tmp
    sudo /tmp/aws/install
    rm -rf /tmp/aws /tmp/awscliv2.zip
    log_success "AWS CLI v2 installed"
fi

# k9s (Kubernetes TUI)
if ! command -v k9s &> /dev/null; then
    curl -sS https://webinstall.dev/k9s | bash
    log_success "k9s installed"
fi

# ============================================================================
# STEP 11: INSTALL FRAPPE DEPENDENCIES
# ============================================================================

log_step "STEP 11: Installing Frappe/ERPNext Dependencies..."

# wkhtmltopdf (for PDF generation)
if ! command -v wkhtmltopdf &> /dev/null; then
    WKHTMLTOX_VERSION="0.12.6.1-3"
    WKHTMLTOX_FILE="wkhtmltox_${WKHTMLTOX_VERSION}.$(lsb_release -cs)_amd64.deb"
    
    wget -q "https://github.com/wkhtmltopdf/packaging/releases/download/${WKHTMLTOX_VERSION}/${WKHTMLTOX_FILE}" -O /tmp/wkhtmltox.deb 2>/dev/null || \
        wget -q "https://github.com/wkhtmltopdf/packaging/releases/download/0.12.6-1/wkhtmltox_0.12.6-1.focal_amd64.deb" -O /tmp/wkhtmltox.deb
    
    sudo apt-get install -y /tmp/wkhtmltox.deb || log_warning "wkhtmltopdf installation failed - manual install may be needed"
    rm -f /tmp/wkhtmltox.deb
    log_success "wkhtmltopdf installed"
fi

# Supervisor (for Frappe background workers)
sudo apt-get install -y supervisor

# Fonts for PDF generation
sudo apt-get install -y \
    fonts-liberation \
    fonts-dejavu-core \
    fonts-freefont-ttf

log_success "Frappe dependencies installed"

# ============================================================================
# STEP 12: SETUP MARIADB FOR FRAPPE
# ============================================================================

log_step "STEP 12: Configuring MariaDB for Frappe..."

# Create Frappe-optimized MariaDB config
MARIADB_CONF="/etc/mysql/mariadb.conf.d/99-frappe.cnf"
if [ ! -f "$MARIADB_CONF" ]; then
    sudo tee "$MARIADB_CONF" > /dev/null << 'EOF'
# Frappe/ERPNext optimized MariaDB configuration

[mysqld]
# InnoDB settings
innodb-file-format=barracuda
innodb-file-per-table=1
innodb-large-prefix=1
innodb-buffer-pool-size=256M
innodb-log-file-size=64M

# Character set
character-set-client-handshake=FALSE
character-set-server=utf8mb4
collation-server=utf8mb4_unicode_ci

# Barracuda settings
innodb_default_row_format=DYNAMIC

[mysql]
default-character-set=utf8mb4
EOF
    
    if [ "$IS_WSL" = false ]; then
        sudo systemctl restart mariadb
    fi
    log_success "MariaDB configured for Frappe"
else
    log_success "MariaDB Frappe config already exists"
fi

# ============================================================================
# STEP 13: CREATE PROJECT DIRECTORIES
# ============================================================================

log_step "STEP 13: Creating project directories..."

# Create standard directory structure
mkdir -p "$HOME/projects"
mkdir -p "$HOME/projects/personal"
mkdir -p "$HOME/projects/work"
mkdir -p "$HOME/projects/frappe"
mkdir -p "$HOME/.local/bin"
mkdir -p "$HOME/.config"
mkdir -p "$HOME/backups"

log_success "Project directories created"

# ============================================================================
# STEP 14: INSTALL ADDITIONAL TOOLS
# ============================================================================

log_step "STEP 14: Installing additional development tools..."

# GitHub CLI
if ! command -v gh &> /dev/null; then
    type -p curl >/dev/null || sudo apt install curl -y
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
    sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
    sudo apt update
    sudo apt install gh -y
    log_success "GitHub CLI installed"
fi

# lazygit (TUI for git)
if ! command -v lazygit &> /dev/null; then
    LAZYGIT_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep -Po '"tag_name": "v\K[^"]*')
    curl -Lo /tmp/lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz"
    tar xf /tmp/lazygit.tar.gz -C /tmp lazygit
    sudo install /tmp/lazygit /usr/local/bin
    rm /tmp/lazygit /tmp/lazygit.tar.gz
    log_success "lazygit installed"
fi

# direnv (for automatic env loading)
sudo apt-get install -y direnv

# mkcert (for local HTTPS)
if ! command -v mkcert &> /dev/null; then
    curl -JLO "https://dl.filippo.io/mkcert/latest?for=linux/amd64"
    chmod +x mkcert-v*-linux-amd64
    sudo mv mkcert-v*-linux-amd64 /usr/local/bin/mkcert
    mkcert -install
    log_success "mkcert installed"
fi

# ============================================================================
# STEP 15: SETUP DOTFILES
# ============================================================================

log_step "STEP 15: Setting up dotfiles..."

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Run dotfiles installer if it exists
if [ -f "$SCRIPT_DIR/install-dotfiles.sh" ]; then
    chmod +x "$SCRIPT_DIR/install-dotfiles.sh"
    "$SCRIPT_DIR/install-dotfiles.sh"
else
    log_warning "install-dotfiles.sh not found - run it separately"
fi

# ============================================================================
# COMPLETION
# ============================================================================

echo -e "${GREEN}"
cat << 'EOF'

╔══════════════════════════════════════════════════════════════════════════════╗
║                         UBUNTU SETUP COMPLETE! 🎉                            ║
╚══════════════════════════════════════════════════════════════════════════════╝

EOF
echo -e "${NC}"

echo -e "${YELLOW}INSTALLED TOOLS:${NC}"
echo "  • Zsh + Oh-My-Zsh + Plugins"
echo "  • Python $PYTHON_VERSION (via pyenv) + pip packages"
echo "  • Node.js $NODE_VERSION (via nvm) + npm packages"
echo "  • Java $JAVA_VERSION"
echo "  • Docker + Docker Compose"
echo "  • MariaDB, PostgreSQL, Redis, MongoDB"
echo "  • Nginx + Certbot"
echo "  • kubectl, Helm, Terraform"
echo "  • AWS CLI, GitHub CLI"
echo "  • frappe-bench, wkhtmltopdf"
echo ""
echo -e "${YELLOW}NEXT STEPS:${NC}"
echo ""
echo "1. Restart your terminal or run: source ~/.zshrc"
echo ""
echo "2. Configure Git:"
echo "   git config --global user.name 'Your Name'"
echo "   git config --global user.email 'your@email.com'"
echo ""
echo "3. Configure AWS CLI:"
echo "   aws configure"
echo ""
echo "4. Create a Frappe bench:"
echo "   cd ~/projects/frappe"
echo "   bench init frappe-bench"
echo "   cd frappe-bench"
echo "   bench new-site mysite.localhost"
echo ""
echo "5. Start Docker Desktop (if WSL) and enable WSL2 integration"
echo ""
echo -e "${CYAN}Happy Coding! 🚀${NC}"
echo ""

# Log completion
echo "Ubuntu Developer Setup completed at $(date)" >> "$HOME/.ubuntu-setup-log"

