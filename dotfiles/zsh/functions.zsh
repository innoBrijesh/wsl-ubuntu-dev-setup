#===============================================================================
#
#   BRIJESH-DEVAGENT: Zsh Functions
#   
#   Reusable shell functions for development productivity.
#   Organized by category for easy maintenance.
#
#   Author: Brijesh-DevAgent
#   Version: 1.0.0
#
#===============================================================================

# ============================================================================
# DIRECTORY FUNCTIONS
# ============================================================================

# Create directory and cd into it
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Create a temporary directory and cd into it
tmpdir() {
    local dir=$(mktemp -d)
    echo "Created temp dir: $dir"
    cd "$dir"
}

# Go up N directories
up() {
    local d=""
    local limit="${1:-1}"
    for ((i = 1; i <= limit; i++)); do
        d="../$d"
    done
    cd "$d" || return 1
}

# Find directory and cd into it
fcd() {
    local dir
    dir=$(find ${1:-.} -type d 2>/dev/null | fzf +m) && cd "$dir"
}

# ============================================================================
# FILE FUNCTIONS
# ============================================================================

# Extract archives of various formats
extract() {
    if [ -z "$1" ]; then
        echo "Usage: extract <file>"
        return 1
    fi
    
    if [ ! -f "$1" ]; then
        echo "'$1' is not a valid file"
        return 1
    fi
    
    case "$1" in
        *.tar.bz2)   tar xvjf "$1"    ;;
        *.tar.gz)    tar xvzf "$1"    ;;
        *.tar.xz)    tar xvJf "$1"    ;;
        *.bz2)       bunzip2 "$1"     ;;
        *.rar)       unrar x "$1"     ;;
        *.gz)        gunzip "$1"      ;;
        *.tar)       tar xvf "$1"     ;;
        *.tbz2)      tar xvjf "$1"    ;;
        *.tgz)       tar xvzf "$1"    ;;
        *.zip)       unzip "$1"       ;;
        *.Z)         uncompress "$1"  ;;
        *.7z)        7z x "$1"        ;;
        *.xz)        unxz "$1"        ;;
        *.zst)       unzstd "$1"      ;;
        *)           echo "'$1' cannot be extracted via extract()" ;;
    esac
}

# Create a backup of a file
backup() {
    if [ -z "$1" ]; then
        echo "Usage: backup <file>"
        return 1
    fi
    cp "$1" "$1.bak.$(date +%Y%m%d_%H%M%S)"
}

# Find file by name
ff() {
    find . -type f -iname "*$1*" 2>/dev/null
}

# Find directory by name (renamed from fd to avoid conflict with fd-find package)
finddir() {
    find . -type d -iname "*$1*" 2>/dev/null
}

# Search in files (with context)
search() {
    if [ -z "$1" ]; then
        echo "Usage: search <pattern> [directory]"
        return 1
    fi
    grep -rn --color=auto "$1" "${2:-.}"
}

# ============================================================================
# GIT FUNCTIONS
# ============================================================================

# Git clone and cd into directory
gclone() {
    git clone "$1" && cd "$(basename "$1" .git)"
}

# Git add, commit, and push
gacp() {
    if [ -z "$1" ]; then
        echo "Usage: gacp <commit message>"
        return 1
    fi
    git add -A && git commit -m "$1" && git push
}

# Git add and commit
gac() {
    if [ -z "$1" ]; then
        echo "Usage: gac <commit message>"
        return 1
    fi
    git add -A && git commit -m "$1"
}

# Git checkout new branch from main/master
gnb() {
    if [ -z "$1" ]; then
        echo "Usage: gnb <branch-name>"
        return 1
    fi
    local main_branch=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@')
    main_branch=${main_branch:-main}
    git checkout "$main_branch" && git pull && git checkout -b "$1"
}

# Git delete merged branches
gclean-branches() {
    local main_branch=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@')
    main_branch=${main_branch:-main}
    git checkout "$main_branch" && git branch --merged | grep -v "^\*\|main\|master\|develop" | xargs -r git branch -d
}

# Interactive git add with fzf
gadd() {
    git status -s | fzf -m --preview 'git diff --color=always {2}' | awk '{print $2}' | xargs -r git add
}

# Interactive git checkout branch with fzf
gswitch() {
    local branch=$(git branch -a | fzf | tr -d ' ')
    if [ -n "$branch" ]; then
        if [[ "$branch" == remotes/* ]]; then
            git checkout -t "$branch"
        else
            git checkout "$branch"
        fi
    fi
}

# Show git log with fzf and preview
gshow() {
    git log --oneline | fzf --preview 'git show --color=always {1}'
}

# ============================================================================
# DOCKER FUNCTIONS
# ============================================================================

# Docker exec into a running container
denter() {
    if [ -z "$1" ]; then
        echo "Usage: denter <container_name_or_id> [command]"
        return 1
    fi
    docker exec -it "$1" "${2:-/bin/sh}"
}

# Interactive docker container selection with fzf
dselect() {
    docker ps | fzf --header-lines=1 | awk '{print $1}'
}

# Enter a container selected via fzf
dexfzf() {
    local container=$(docker ps | fzf --header-lines=1 | awk '{print $1}')
    if [ -n "$container" ]; then
        docker exec -it "$container" /bin/sh
    fi
}

# Follow logs of a container selected via fzf
dlogfzf() {
    local container=$(docker ps | fzf --header-lines=1 | awk '{print $1}')
    if [ -n "$container" ]; then
        docker logs -f "$container"
    fi
}

# Stop and remove a container
dstoprem() {
    docker stop "$1" && docker rm "$1"
}

# Clean up docker resources
dcleanup() {
    echo "Removing stopped containers..."
    docker container prune -f
    echo "Removing unused images..."
    docker image prune -f
    echo "Removing unused volumes..."
    docker volume prune -f
    echo "Removing unused networks..."
    docker network prune -f
    echo "Cleanup complete!"
}

# ============================================================================
# KUBERNETES FUNCTIONS
# ============================================================================

# Get pods with fzf and describe
kpod() {
    local pod=$(kubectl get pods | fzf --header-lines=1 | awk '{print $1}')
    if [ -n "$pod" ]; then
        kubectl describe pod "$pod"
    fi
}

# Exec into a pod selected via fzf
kexfzf() {
    local pod=$(kubectl get pods | fzf --header-lines=1 | awk '{print $1}')
    if [ -n "$pod" ]; then
        kubectl exec -it "$pod" -- /bin/sh
    fi
}

# Logs of a pod selected via fzf
klogfzf() {
    local pod=$(kubectl get pods | fzf --header-lines=1 | awk '{print $1}')
    if [ -n "$pod" ]; then
        kubectl logs -f "$pod"
    fi
}

# ============================================================================
# FRAPPE / ERPNEXT FUNCTIONS
# ============================================================================

# Create a new Frappe site quickly
frappe-new-site() {
    if [ -z "$1" ]; then
        echo "Usage: frappe-new-site <site-name>"
        return 1
    fi
    bench new-site "$1" --mariadb-root-password root --admin-password admin
    bench --site "$1" install-app erpnext
    echo "Site '$1' created with ERPNext installed"
}

# Start Frappe development server with specific site
frappe-dev() {
    local site="${1:-$(cat sites/currentsite.txt 2>/dev/null)}"
    if [ -z "$site" ]; then
        echo "Usage: frappe-dev [site-name]"
        return 1
    fi
    bench --site "$site" set-config developer_mode 1
    bench clear-cache
    bench start
}

# Run bench console with site
frappe-console() {
    local site="${1:-$(cat sites/currentsite.txt 2>/dev/null)}"
    if [ -z "$site" ]; then
        echo "Usage: frappe-console [site-name]"
        return 1
    fi
    bench --site "$site" console
}

# Quick backup of current site
frappe-backup() {
    local site="${1:-$(cat sites/currentsite.txt 2>/dev/null)}"
    if [ -z "$site" ]; then
        echo "Usage: frappe-backup [site-name]"
        return 1
    fi
    bench --site "$site" backup --with-files
    echo "Backup completed for site: $site"
}

# Migrate and clear cache
frappe-refresh() {
    local site="${1:-$(cat sites/currentsite.txt 2>/dev/null)}"
    if [ -z "$site" ]; then
        echo "Usage: frappe-refresh [site-name]"
        return 1
    fi
    bench --site "$site" migrate
    bench --site "$site" clear-cache
    bench --site "$site" clear-website-cache
    echo "Site '$site' refreshed"
}

# ============================================================================
# PYTHON FUNCTIONS
# ============================================================================

# Create and activate virtual environment
mkvirtualenv() {
    local name="${1:-venv}"
    python -m venv "$name"
    source "$name/bin/activate"
    pip install --upgrade pip
    echo "Virtual environment '$name' created and activated"
}

# Quick Django project setup
django-init() {
    if [ -z "$1" ]; then
        echo "Usage: django-init <project-name>"
        return 1
    fi
    mkvirtualenv venv
    pip install django
    django-admin startproject "$1" .
    echo "Django project '$1' initialized"
}

# Quick Flask project setup
flask-init() {
    if [ -z "$1" ]; then
        echo "Usage: flask-init <project-name>"
        return 1
    fi
    mkdir -p "$1" && cd "$1"
    mkvirtualenv venv
    pip install flask
    cat > app.py << 'EOF'
from flask import Flask

app = Flask(__name__)

@app.route('/')
def hello():
    return 'Hello, World!'

if __name__ == '__main__':
    app.run(debug=True)
EOF
    echo "Flask project '$1' initialized"
}

# ============================================================================
# NODE.JS FUNCTIONS
# ============================================================================

# Initialize a new npm project
npm-init() {
    if [ -z "$1" ]; then
        echo "Usage: npm-init <project-name>"
        return 1
    fi
    mkdir -p "$1" && cd "$1"
    npm init -y
    echo "npm project '$1' initialized"
}

# Clean install (remove node_modules and reinstall)
npm-clean() {
    rm -rf node_modules package-lock.json
    npm install
}

# Update all packages to latest
npm-update-all() {
    npx npm-check-updates -u
    npm install
}

# ============================================================================
# NETWORK FUNCTIONS
# ============================================================================

# Get local IP addresses
myips() {
    echo "Local IPs:"
    hostname -I | tr ' ' '\n' | grep -v '^$'
    echo ""
    echo "Public IP:"
    curl -s ifconfig.me && echo
}

# Check if port is in use
port() {
    if [ -z "$1" ]; then
        echo "Usage: port <port-number>"
        return 1
    fi
    lsof -i :"$1"
}

# Kill process on port
killport() {
    if [ -z "$1" ]; then
        echo "Usage: killport <port-number>"
        return 1
    fi
    local pid=$(lsof -t -i:"$1")
    if [ -n "$pid" ]; then
        kill -9 "$pid"
        echo "Killed process $pid on port $1"
    else
        echo "No process found on port $1"
    fi
}

# Test connection to host:port
testconn() {
    if [ -z "$1" ] || [ -z "$2" ]; then
        echo "Usage: testconn <host> <port>"
        return 1
    fi
    nc -zv "$1" "$2" 2>&1
}

# ============================================================================
# AWS FUNCTIONS
# ============================================================================

# Switch AWS profile
aws-profile() {
    if [ -z "$1" ]; then
        echo "Available profiles:"
        aws configure list-profiles
        echo ""
        echo "Current: $AWS_PROFILE"
        return
    fi
    export AWS_PROFILE="$1"
    echo "Switched to AWS profile: $1"
}

# Get AWS account info
aws-info() {
    echo "Account:"
    aws sts get-caller-identity
    echo ""
    echo "Region: $AWS_DEFAULT_REGION"
    echo "Profile: $AWS_PROFILE"
}

# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

# Calculate simple math
calc() {
    echo "scale=2; $*" | bc
}

# JSON pretty print
jsonpp() {
    if [ -p /dev/stdin ]; then
        cat | python -m json.tool
    elif [ -f "$1" ]; then
        python -m json.tool "$1"
    else
        echo "$1" | python -m json.tool
    fi
}

# URL encode
urlencode() {
    python -c "import urllib.parse; print(urllib.parse.quote('$1'))"
}

# URL decode
urldecode() {
    python -c "import urllib.parse; print(urllib.parse.unquote('$1'))"
}

# Base64 encode
b64e() {
    echo -n "$1" | base64
}

# Base64 decode
b64d() {
    echo "$1" | base64 -d && echo
}

# Generate random password
genpass() {
    local length="${1:-24}"
    openssl rand -base64 "$length" | head -c "$length" && echo
}

# Stopwatch
stopwatch() {
    local start=$(date +%s)
    echo "Stopwatch started. Press Ctrl+C to stop."
    while true; do
        local now=$(date +%s)
        local elapsed=$((now - start))
        printf "\r%02d:%02d:%02d" $((elapsed/3600)) $((elapsed%3600/60)) $((elapsed%60))
        sleep 1
    done
}

# Timer (countdown)
timer() {
    if [ -z "$1" ]; then
        echo "Usage: timer <seconds>"
        return 1
    fi
    local end=$(($(date +%s) + $1))
    while [ $(date +%s) -lt $end ]; do
        local remaining=$((end - $(date +%s)))
        printf "\r%02d:%02d" $((remaining/60)) $((remaining%60))
        sleep 1
    done
    echo -e "\r00:00 - Time's up!"
    # Play a beep if available
    echo -e "\a"
}

# ============================================================================
# HELP FUNCTION
# ============================================================================

# Display available custom functions
devhelp() {
    echo "
╔══════════════════════════════════════════════════════════════════════════════╗
║                    BRIJESH-DEVAGENT: Custom Functions                        ║
╚══════════════════════════════════════════════════════════════════════════════╝

DIRECTORY:
  mkcd <dir>         - Create directory and cd into it
  tmpdir             - Create temp directory and cd into it
  up <n>             - Go up N directories
  fcd                - Find directory with fzf and cd

FILES:
  extract <file>     - Extract various archive formats
  backup <file>      - Create timestamped backup
  ff <pattern>       - Find files by name
  finddir <pattern>  - Find directories by name
  search <pattern>   - Search in files

GIT:
  gclone <url>       - Clone and cd into repo
  gacp <msg>         - Add, commit, and push
  gac <msg>          - Add and commit
  gnb <branch>       - Create new branch from main
  gclean-branches    - Delete merged branches
  gadd               - Interactive add with fzf
  gswitch            - Interactive branch switch with fzf

DOCKER:
  denter <c> [cmd]   - Exec into container
  dexfzf             - Interactive container exec
  dlogfzf            - Interactive container logs
  dcleanup           - Clean up Docker resources

KUBERNETES:
  kpod               - Interactive pod describe
  kexfzf             - Interactive pod exec
  klogfzf            - Interactive pod logs

FRAPPE:
  frappe-new-site    - Create new Frappe site
  frappe-dev         - Start dev server
  frappe-console     - Open bench console
  frappe-backup      - Backup current site
  frappe-refresh     - Migrate and clear cache

PYTHON:
  mkvirtualenv       - Create and activate venv
  django-init        - Initialize Django project
  flask-init         - Initialize Flask project

NODE.JS:
  npm-init           - Initialize npm project
  npm-clean          - Clean reinstall
  npm-update-all     - Update all packages

NETWORK:
  myips              - Show local and public IPs
  port <n>           - Check if port is in use
  killport <n>       - Kill process on port
  testconn <h> <p>   - Test connection

AWS:
  aws-profile [p]    - Switch AWS profile
  aws-info           - Show AWS account info

UTILITIES:
  calc <expr>        - Calculate math
  jsonpp             - Pretty print JSON
  urlencode/decode   - URL encode/decode
  b64e/b64d          - Base64 encode/decode
  genpass [len]      - Generate random password
  stopwatch          - Start a stopwatch
  timer <seconds>    - Countdown timer
"
}

