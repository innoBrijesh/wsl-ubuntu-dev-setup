#===============================================================================
#
#   BRIJESH-DEVAGENT: Zsh Aliases
#   
#   Comprehensive aliases for development productivity.
#   Organized by category for easy maintenance.
#
#   Author: Brijesh-DevAgent
#   Version: 1.0.0
#
#===============================================================================

# ============================================================================
# NAVIGATION
# ============================================================================

# Quick navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

# Common directories
alias home='cd ~'
alias projects='cd ~/projects'
alias work='cd ~/projects/work'
alias personal='cd ~/projects/personal'
alias frappe-projects='cd ~/projects/frappe'
alias downloads='cd ~/Downloads'
alias desktop='cd ~/Desktop'
alias tmp='cd /tmp'

# ============================================================================
# LS ENHANCEMENTS (using eza/exa if available)
# ============================================================================

if command -v eza &> /dev/null; then
    # eza is the maintained fork of exa
    alias ls='eza --icons'
    alias ll='eza -la --icons --git'
    alias la='eza -a --icons'
    alias lt='eza -T --icons --git-ignore -L 2'
    alias ltt='eza -T --icons --git-ignore -L 3'
    alias lr='eza -R --icons --git-ignore'
elif command -v exa &> /dev/null; then
    # Fallback to exa if installed
    alias ls='exa --icons'
    alias ll='exa -la --icons --git'
    alias la='exa -a --icons'
    alias lt='exa -T --icons --git-ignore -L 2'
    alias ltt='exa -T --icons --git-ignore -L 3'
    alias lr='exa -R --icons --git-ignore'
else
    alias ls='ls --color=auto'
    alias ll='ls -alF'
    alias la='ls -A'
    alias lt='tree -L 2'
    alias ltt='tree -L 3'
fi

# Always use color
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias diff='diff --color=auto'

# ============================================================================
# FILE OPERATIONS
# ============================================================================

# Safety first
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# Create directories with parents
alias mkdir='mkdir -pv'

# Make file executable
alias +x='chmod +x'

# Cat with syntax highlighting (using bat)
if command -v bat &> /dev/null; then
    alias cat='bat --paging=never'
    alias catp='bat'  # Cat with pager
fi

# ============================================================================
# GIT ALIASES (in addition to oh-my-zsh git plugin)
# ============================================================================

# Status
alias gs='git status'
alias gss='git status -s'
alias gsb='git status -sb'

# Add
alias ga='git add'
alias gaa='git add --all'
alias gap='git add -p'

# Commit
alias gc='git commit'
alias gcm='git commit -m'
alias gca='git commit --amend'
alias gcan='git commit --amend --no-edit'
alias gcae='git commit --amend --allow-empty-message -m ""'

# Push/Pull
alias gp='git push'
alias gpf='git push --force-with-lease'
alias gpl='git pull'
alias gplr='git pull --rebase'

# Branch
alias gb='git branch'
alias gba='git branch -a'
alias gbd='git branch -d'
alias gbD='git branch -D'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gsw='git switch'
alias gsc='git switch -c'

# Merge/Rebase
alias gm='git merge'
alias grb='git rebase'
alias grbi='git rebase -i'
alias grbc='git rebase --continue'
alias grba='git rebase --abort'

# Log
alias gl='git log --oneline -15'
alias gll='git log --oneline -30'
alias glg='git log --graph --oneline --decorate -15'
alias glog='git log --graph --pretty=format:"%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset" --abbrev-commit'

# Diff
alias gd='git diff'
alias gds='git diff --staged'
alias gdc='git diff --cached'

# Stash
alias gst='git stash'
alias gstp='git stash pop'
alias gstl='git stash list'
alias gstd='git stash drop'
alias gsta='git stash apply'

# Reset
alias grh='git reset HEAD'
alias grhh='git reset HEAD --hard'
alias grhs='git reset HEAD --soft'

# Fetch
alias gf='git fetch'
alias gfa='git fetch --all'
alias gfo='git fetch origin'

# Remote
alias gr='git remote'
alias grv='git remote -v'

# Clean
alias gclean='git clean -fd'
alias gpristine='git reset --hard && git clean -fdx'

# Quick operations
alias gwip='git add -A && git commit -m "WIP"'
alias gsave='git add -A && git commit -m "SAVEPOINT"'
alias gundo='git reset HEAD~1 --soft'

# ============================================================================
# DOCKER ALIASES
# ============================================================================

# Docker basics
alias d='docker'
alias dps='docker ps'
alias dpsa='docker ps -a'
alias di='docker images'
alias drm='docker rm'
alias drmi='docker rmi'
alias dex='docker exec -it'
alias dlogs='docker logs -f'
alias dprune='docker system prune -af'
alias dvprune='docker volume prune -f'
alias diprune='docker image prune -af'

# Docker Compose
alias dc='docker compose'
alias dcu='docker compose up'
alias dcud='docker compose up -d'
alias dcd='docker compose down'
alias dcr='docker compose restart'
alias dcl='docker compose logs -f'
alias dcb='docker compose build'
alias dcps='docker compose ps'
alias dcexec='docker compose exec'

# Docker quick commands
alias dstop='docker stop $(docker ps -q)'
alias dkill='docker kill $(docker ps -q)'
alias drma='docker rm $(docker ps -aq)'
alias drmia='docker rmi $(docker images -q)'

# ============================================================================
# KUBERNETES ALIASES
# ============================================================================

# kubectl basics
alias k='kubectl'
alias kx='kubectx'
alias kn='kubens'

# Get resources
alias kg='kubectl get'
alias kgp='kubectl get pods'
alias kgpa='kubectl get pods --all-namespaces'
alias kgd='kubectl get deployments'
alias kgs='kubectl get services'
alias kgi='kubectl get ingress'
alias kgn='kubectl get nodes'
alias kgpv='kubectl get pv'
alias kgpvc='kubectl get pvc'
alias kgsec='kubectl get secrets'
alias kgcm='kubectl get configmaps'

# Describe
alias kd='kubectl describe'
alias kdp='kubectl describe pod'
alias kds='kubectl describe service'
alias kdd='kubectl describe deployment'

# Logs
alias kl='kubectl logs'
alias klf='kubectl logs -f'
alias klt='kubectl logs --tail=100'

# Exec
alias kex='kubectl exec -it'
alias kexsh='kubectl exec -it -- /bin/sh'
alias kexbash='kubectl exec -it -- /bin/bash'

# Apply/Delete
alias ka='kubectl apply -f'
alias kd='kubectl delete -f'
alias kdel='kubectl delete'

# Port forward
alias kpf='kubectl port-forward'

# Context
alias kcgc='kubectl config get-contexts'
alias kcuc='kubectl config use-context'

# Helm
alias h='helm'
alias hi='helm install'
alias hu='helm upgrade'
alias hd='helm delete'
alias hl='helm list'
alias hs='helm search'

# ============================================================================
# PYTHON ALIASES
# ============================================================================

# Python basics
alias py='python'
alias py3='python3'
alias ipy='ipython'
alias pip='pip3'
alias pipi='pip install'
alias pipu='pip install --upgrade'
alias pipun='pip uninstall'
alias pipf='pip freeze'
alias pipreq='pip freeze > requirements.txt'

# Virtual environments
alias venv='python -m venv venv'
alias activate='source venv/bin/activate'
alias deact='deactivate'
alias mkvenv='python -m venv venv && source venv/bin/activate && pip install --upgrade pip'

# uv (fast pip replacement)
alias uv='uv'
alias uvp='uv pip'
alias uvi='uv pip install'
alias uvs='uv pip sync'

# Django
alias dj='python manage.py'
alias djr='python manage.py runserver'
alias djm='python manage.py migrate'
alias djmm='python manage.py makemigrations'
alias djs='python manage.py shell'
alias djsh='python manage.py shell_plus'
alias djsu='python manage.py createsuperuser'
alias djcs='python manage.py collectstatic --noinput'

# Flask
alias flask='python -m flask'
alias flaskr='flask run'
alias flaskd='flask run --debug'

# Testing
alias pytest='python -m pytest'
alias pytestv='python -m pytest -v'
alias pytestcov='python -m pytest --cov'

# ============================================================================
# NODE.JS / NPM / PNPM / YARN ALIASES
# ============================================================================

# npm
alias ni='npm install'
alias nig='npm install -g'
alias nid='npm install --save-dev'
alias nup='npm update'
alias nun='npm uninstall'
alias nr='npm run'
alias nrd='npm run dev'
alias nrb='npm run build'
alias nrs='npm run start'
alias nrt='npm run test'
alias nrl='npm run lint'
alias nrf='npm run format'
alias nci='npm ci'
alias npx='npx --yes'

# pnpm
alias pn='pnpm'
alias pni='pnpm install'
alias pna='pnpm add'
alias pnad='pnpm add -D'
alias pnr='pnpm run'
alias pnrd='pnpm run dev'
alias pnrb='pnpm run build'
alias pnrs='pnpm run start'
alias pnrt='pnpm run test'
alias pnx='pnpm dlx'

# yarn
alias y='yarn'
alias ya='yarn add'
alias yad='yarn add -D'
alias yr='yarn run'
alias yd='yarn dev'
alias yb='yarn build'
alias ys='yarn start'
alias yt='yarn test'

# ============================================================================
# FRAPPE / ERPNEXT ALIASES (CRITICAL)
# ============================================================================

# Bench basics
alias b='bench'
alias bs='bench start'
alias bsu='bench setup'
alias bup='bench update'
alias bupa='bench update --reset'
alias bm='bench migrate'
alias bmi='bench --site all migrate'

# Site management
alias bns='bench new-site'
alias bds='bench drop-site'
alias bus='bench use'
alias bsm='bench set-maintenance-mode'

# App management
alias bga='bench get-app'
alias bia='bench install-app'
alias bra='bench remove-app'
alias bna='bench new-app'

# Development
alias bc='bench console'
alias bpy='bench python'
alias bmake='bench make-app'
alias bex='bench execute'
alias brb='bench build'
alias brba='bench build --app'
alias bw='bench watch'
alias bcc='bench clear-cache'
alias bcw='bench clear-website-cache'

# Database
alias bdb='bench mariadb'
alias bbackup='bench backup'
alias brestore='bench restore'
alias bsql='bench --site all execute frappe.db.sql'

# Testing
alias btest='bench run-tests'
alias btesta='bench run-tests --app'
alias btestm='bench run-tests --module'

# Production
alias bprod='bench setup production'
alias bsupervisor='bench setup supervisor'
alias bnginx='bench setup nginx'
alias brestart='sudo supervisorctl restart all'
alias bstatus='sudo supervisorctl status'

# Quick site commands (replace SITE_NAME with your site)
alias bsite='bench --site'

# ============================================================================
# AWS ALIASES
# ============================================================================

# AWS CLI
alias aws-whoami='aws sts get-caller-identity'
alias aws-regions='aws ec2 describe-regions --output table'
alias aws-s3ls='aws s3 ls'

# EC2
alias aws-ec2='aws ec2 describe-instances --output table'
alias aws-ec2-running='aws ec2 describe-instances --filters "Name=instance-state-name,Values=running" --output table'

# ECS
alias aws-ecs-clusters='aws ecs list-clusters'
alias aws-ecs-services='aws ecs list-services --cluster'

# Lambda
alias aws-lambda='aws lambda list-functions'

# Profiles
alias awsp='export AWS_PROFILE='

# ============================================================================
# TERRAFORM ALIASES
# ============================================================================

alias tf='terraform'
alias tfi='terraform init'
alias tfp='terraform plan'
alias tfa='terraform apply'
alias tfaa='terraform apply -auto-approve'
alias tfd='terraform destroy'
alias tfda='terraform destroy -auto-approve'
alias tfo='terraform output'
alias tfs='terraform show'
alias tfv='terraform validate'
alias tff='terraform fmt'
alias tfr='terraform refresh'
alias tfw='terraform workspace'

# ============================================================================
# SYSTEM ALIASES
# ============================================================================

# System info
alias sysinfo='neofetch 2>/dev/null || hostnamectl'
alias meminfo='free -h'
alias cpuinfo='lscpu'
alias diskinfo='df -h'
alias diskuse='du -sh * | sort -h'
alias ports='netstat -tulanp'
alias listening='ss -tulanp | grep LISTEN'

# Process management
alias psg='ps aux | grep -v grep | grep -i'
alias kill9='kill -9'
alias killall9='killall -9'

# Network
alias myip='curl -s ifconfig.me && echo'
alias localip="hostname -I | awk '{print \$1}'"
alias pingg='ping 8.8.8.8'
alias speedtest='curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python -'

# Clipboard (WSL)
alias clip='clip.exe'
alias pbcopy='clip.exe'
alias pbpaste='powershell.exe Get-Clipboard'

# ============================================================================
# MISCELLANEOUS
# ============================================================================

# Quick edit configs
alias zshrc='${EDITOR:-vim} ~/.zshrc'
alias aliases='${EDITOR:-vim} ~/.zsh/aliases.zsh'
alias functions='${EDITOR:-vim} ~/.zsh/functions.zsh'
alias exports='${EDITOR:-vim} ~/.zsh/exports.zsh'
alias gitconfig='${EDITOR:-vim} ~/.gitconfig'
alias sshconfig='${EDITOR:-vim} ~/.ssh/config'
alias hosts='sudo ${EDITOR:-vim} /etc/hosts'

# Reload shell
alias reload='source ~/.zshrc'
alias reload!='exec zsh'

# Weather
alias weather='curl wttr.in'
alias weatherf='curl "wttr.in?format=3"'

# Time
alias now='date +"%Y-%m-%d %H:%M:%S"'
alias week='date +%V'
alias epoch='date +%s'

# Generate random strings
alias uuid='uuidgen'
alias password='openssl rand -base64 24'
alias secret='openssl rand -hex 32'

# Quick server
alias serve='python -m http.server 8000'
alias servephp='php -S localhost:8000'

# Open in file manager (WSL)
alias open='explorer.exe .'
alias o='explorer.exe .'

# lazygit
alias lg='lazygit'

# htop
alias top='htop'

# Clear
alias c='clear'
alias cls='clear'

# History
alias h='history'
alias hg='history | grep'

# ============================================================================
# FUN ALIASES
# ============================================================================

alias please='sudo'
alias fucking='sudo'
alias yolo='git push --force'
alias shrug='echo "¯\_(ツ)_/¯"'

