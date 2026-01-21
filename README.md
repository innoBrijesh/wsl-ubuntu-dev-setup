# 🚀 Brijesh-DevAgent: WSL Ubuntu Developer Environment

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platform](https://img.shields.io/badge/Platform-Windows%2011%20%2B%20WSL2-blue.svg)](https://docs.microsoft.com/en-us/windows/wsl/)
[![Frappe](https://img.shields.io/badge/Frappe-Ready-green.svg)](https://frappeframework.com/)

A **one-click developer environment setup** for Windows 11 with WSL2 Ubuntu, optimized for **Frappe/ERPNext** development and full-stack web development.

## 📋 What's Included

### Windows Setup
- **WSL2 Ubuntu** (latest LTS)
- **Docker Desktop** with WSL2 backend
- **VS Code** with Remote-WSL extension
- **Git** for Windows
- **Browsers**: Chrome, Brave, Edge
- **Communication**: Teams, Slack, Zoom, Skype
- **Developer Tools**: Postman, DBeaver, GitHub Desktop, AWS CLI
- **Kubernetes**: kubectl, Helm, K9s
- **Infrastructure**: Terraform

### Ubuntu/WSL Setup
- **Shell**: Zsh + Oh-My-Zsh + Plugins (autosuggestions, syntax-highlighting)
- **Python**: via pyenv (3.12) with Django, Flask, Frappe-bench
- **Node.js**: via nvm (20.x LTS) with npm, pnpm, yarn
- **Java**: OpenJDK 11
- **Databases**: MariaDB, PostgreSQL, Redis, MongoDB
- **Containers**: Docker, Docker Compose
- **Web Server**: Nginx, Certbot
- **Cloud**: AWS CLI, kubectl, Helm, Terraform

### Dotfiles
- **`.zshrc`**: Modular Zsh configuration
- **`aliases.zsh`**: 200+ productivity aliases
- **`functions.zsh`**: 50+ helper functions
- **`exports.zsh`**: Environment variables
- **`.gitconfig`**: Git best practices
- **`.tmux.conf`**: Tmux configuration

### VS Code
- **70+ extensions** for full-stack development
- **Optimized settings.json** with format-on-save
- **Theme**: One Dark Pro + Material Icons

---

## 🛠️ Quick Start

### Prerequisites
- Windows 11 (Build 19041+)
- Administrator access
- Internet connection
- 30+ GB free disk space

### Step 1: Windows Setup (Run on Windows)

1. Open **PowerShell as Administrator** (Right-click → Run as Administrator)
2. Enable script execution and clone:
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
   cd $HOME\Downloads
   git clone https://github.com/innoBrijesh/wsl-ubuntu-dev-setup.git
   cd wsl-ubuntu-dev-setup
   ```
3. Run Windows setup:
   ```powershell
   .\setup-windows.ps1
   ```
4. **⚠️ RESTART YOUR COMPUTER** (Required for WSL2 to activate)

### Step 2: Ubuntu Setup (Run in WSL)

1. After restart, open **Windows Terminal**
2. Launch **Ubuntu** from the dropdown (first time: create username/password)
3. Clone and run setup:
   ```bash
   # Clone repository to WSL home directory
   git clone https://github.com/innoBrijesh/wsl-ubuntu-dev-setup.git ~/wsl-ubuntu-dev-setup
   cd ~/wsl-ubuntu-dev-setup
   
   # Make scripts executable and run
   chmod +x *.sh
   ./setup-ubuntu.sh
   ```
4. ☕ **Wait 15-30 minutes** (downloads Python, Node.js, databases, etc.)

### Step 3: Install Dotfiles

```bash
# Still in ~/wsl-ubuntu-dev-setup directory
./install-dotfiles.sh

# Reload shell to apply changes
source ~/.zshrc

# Or simply restart terminal
```

### Step 4: Configure Git

```bash
git config --global user.name "Your Name"
git config --global user.email "your@email.com"

# Optional: Setup SSH key for GitHub
ssh-keygen -t ed25519 -C "your@email.com"
cat ~/.ssh/id_ed25519.pub
# Copy and add to GitHub → Settings → SSH Keys
```

### Step 5: Configure Docker Desktop

1. Open **Docker Desktop** on Windows
2. Go to **Settings** → **General**
   - ✅ Use the WSL 2 based engine
3. Go to **Settings** → **Resources** → **WSL Integration**
   - ✅ Enable integration with Ubuntu
4. Click **Apply & Restart**

### Step 6: VS Code Extensions (Optional)

```bash
cd dotfiles/vscode
chmod +x install-extensions.sh
./install-extensions.sh
```

---

## 📁 Repository Structure

```
wsl-ubuntu-dev-setup/
├── setup-windows.ps1       # Windows packages (Winget)
├── setup-ubuntu.sh         # Ubuntu/WSL full setup
├── install-dotfiles.sh     # Dotfiles installation
├── dotfiles/
│   ├── .zshrc              # Main Zsh config
│   ├── .gitconfig          # Git configuration
│   ├── zsh/
│   │   ├── aliases.zsh     # Shell aliases
│   │   ├── functions.zsh   # Shell functions
│   │   └── exports.zsh     # Environment exports
│   └── vscode/
│       ├── settings.json   # VS Code settings
│       ├── extensions.txt  # Extension list
│       └── install-extensions.sh
└── README.md
```

---

## 🎯 Frappe/ERPNext Workflow

This setup is optimized for Frappe/ERPNext development:

### Quick Commands

```bash
# Create a new bench
cd ~/projects/frappe
bench init frappe-bench
cd frappe-bench

# Create a new site
bench new-site mysite.localhost --mariadb-root-password root

# Install ERPNext
bench get-app erpnext
bench --site mysite.localhost install-app erpnext

# Start development server
bench start
```

### Frappe Aliases

| Alias | Command |
|-------|---------|
| `b` | `bench` |
| `bs` | `bench start` |
| `bm` | `bench migrate` |
| `bc` | `bench console` |
| `bcc` | `bench clear-cache` |
| `bns` | `bench new-site` |
| `bga` | `bench get-app` |
| `bia` | `bench install-app` |
| `btest` | `bench run-tests` |
| `bbackup` | `bench backup` |

### Frappe Functions

| Function | Description |
|----------|-------------|
| `frappe-new-site <name>` | Create new site with ERPNext |
| `frappe-dev [site]` | Start dev server |
| `frappe-console [site]` | Open bench console |
| `frappe-backup [site]` | Backup current site |
| `frappe-refresh [site]` | Migrate and clear cache |

---

## 🔧 Productivity Aliases

### Git
| Alias | Command |
|-------|---------|
| `gs` | `git status` |
| `ga` | `git add` |
| `gaa` | `git add --all` |
| `gcm "msg"` | `git commit -m` |
| `gp` | `git push` |
| `gpl` | `git pull` |
| `gcb <branch>` | `git checkout -b` |
| `gl` | `git log --oneline` |
| `gd` | `git diff` |
| `gst` | `git stash` |
| `gwip` | Add all and commit "WIP" |

### Docker
| Alias | Command |
|-------|---------|
| `d` | `docker` |
| `dc` | `docker compose` |
| `dps` | `docker ps` |
| `dex` | `docker exec -it` |
| `dlogs` | `docker logs -f` |
| `dcu` | `docker compose up` |
| `dcd` | `docker compose down` |
| `dprune` | `docker system prune -af` |

### Kubernetes
| Alias | Command |
|-------|---------|
| `k` | `kubectl` |
| `kgp` | `kubectl get pods` |
| `kgs` | `kubectl get services` |
| `kd` | `kubectl describe` |
| `kl` | `kubectl logs` |
| `kex` | `kubectl exec -it` |

### Python
| Alias | Command |
|-------|---------|
| `py` | `python` |
| `venv` | `python -m venv venv` |
| `activate` | `source venv/bin/activate` |
| `pipi` | `pip install` |
| `dj` | `python manage.py` |
| `djr` | `python manage.py runserver` |

### Node.js
| Alias | Command |
|-------|---------|
| `ni` | `npm install` |
| `nr` | `npm run` |
| `nrd` | `npm run dev` |
| `nrb` | `npm run build` |
| `pn` | `pnpm` |
| `y` | `yarn` |

---

## ⚡ Helper Functions

| Function | Usage | Description |
|----------|-------|-------------|
| `mkcd` | `mkcd dirname` | Create dir and cd |
| `extract` | `extract file.tar.gz` | Extract any archive |
| `backup` | `backup file.txt` | Create timestamped backup |
| `gacp` | `gacp "commit msg"` | Git add, commit, push |
| `gclone` | `gclone <url>` | Clone and cd into repo |
| `denter` | `denter container` | Exec into container |
| `killport` | `killport 3000` | Kill process on port |
| `myips` | `myips` | Show local and public IPs |
| `genpass` | `genpass 32` | Generate random password |
| `devhelp` | `devhelp` | Show all custom functions |

---

## 🛡️ Docker Desktop Configuration

After installing Docker Desktop on Windows:

1. Open Docker Desktop
2. Go to **Settings** → **General**
   - ✅ Use the WSL 2 based engine
3. Go to **Settings** → **Resources** → **WSL Integration**
   - ✅ Enable integration with additional distros: Ubuntu
4. Apply & Restart

---

## 📝 Customization

### Machine-Specific Settings

Create `~/.zshrc.local` for machine-specific overrides:

```bash
# ~/.zshrc.local (not tracked in git)

# Custom aliases
alias myproject='cd ~/projects/myproject'

# Environment variables
export MY_API_KEY="secret"
export DATABASE_URL="postgresql://..."

# AWS Profile
export AWS_PROFILE="myprofile"
```

### Git Credentials

Edit `~/.gitconfig.local`:

```ini
[user]
    name = Your Name
    email = your@email.com
    signingkey = YOUR_GPG_KEY

[credential]
    helper = store
```

---

## 🔄 Updating

To update the environment:

```bash
cd ~/wsl-ubuntu-dev-setup
git pull
./setup-ubuntu.sh  # Re-run for updates
./install-dotfiles.sh  # Re-link dotfiles
source ~/.zshrc
```

---

## 🐛 Troubleshooting

### WSL2 Not Working

```powershell
# Check WSL version
wsl --status

# Update WSL kernel
wsl --update

# Set WSL2 as default
wsl --set-default-version 2
```

### Docker Not Available in WSL

1. Ensure Docker Desktop is running
2. Check WSL integration is enabled
3. Restart WSL: `wsl --shutdown`

### Node/Python Version Issues

```bash
# Reinstall Node
nvm install 20
nvm alias default 20

# Reinstall Python
pyenv install 3.12
pyenv global 3.12
```

### MariaDB Connection Issues

```bash
# Start MariaDB service (native Ubuntu)
sudo systemctl start mariadb

# WSL: Start manually
sudo mysqld_safe &
```

---

## 📜 License

MIT License - Feel free to use and modify!

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

---

## 📧 Contact

Created by **Brijesh-DevAgent** for production-ready developer environments.

---

## 🙏 Acknowledgments

- [Oh-My-Zsh](https://ohmyz.sh/)
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k)
- [Frappe Framework](https://frappeframework.com/)
- [Nerd Fonts](https://www.nerdfonts.com/)

---

**Happy Coding! 🚀**
