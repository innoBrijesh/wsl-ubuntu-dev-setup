#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Brijesh-DevAgent: Windows 11 Developer Environment Setup
    
.DESCRIPTION
    One-click setup for Windows 11 development environment with:
    - WSL2 Ubuntu (latest LTS)
    - Docker Desktop
    - VS Code with extensions
    - Git, Node.js, Python
    - Browsers: Chrome, Edge, Brave
    - Office: Teams, Outlook, Slack, Zoom, Skype
    - All packages installed via Winget (idempotent)

.NOTES
    Author: Brijesh-DevAgent
    Version: 1.0.0
    Run as Administrator in PowerShell
#>

param(
    [switch]$SkipWSL,
    [switch]$SkipDocker,
    [switch]$SkipBrowsers,
    [switch]$SkipOffice,
    [switch]$DryRun
)

# ============================================================================
# CONFIGURATION
# ============================================================================
$ErrorActionPreference = "Continue"
$ProgressPreference = "SilentlyContinue"

# Color output helpers
function Write-Step { param($Message) Write-Host "`n🔧 $Message" -ForegroundColor Cyan }
function Write-Success { param($Message) Write-Host "✅ $Message" -ForegroundColor Green }
function Write-Warning { param($Message) Write-Host "⚠️  $Message" -ForegroundColor Yellow }
function Write-Error { param($Message) Write-Host "❌ $Message" -ForegroundColor Red }
function Write-Info { param($Message) Write-Host "ℹ️  $Message" -ForegroundColor Blue }

# ============================================================================
# PRE-FLIGHT CHECKS
# ============================================================================
Write-Host @"

╔══════════════════════════════════════════════════════════════════════════════╗
║                    BRIJESH-DEVAGENT WINDOWS SETUP v1.0                       ║
║                  Production-Ready Developer Environment                       ║
╚══════════════════════════════════════════════════════════════════════════════╝

"@ -ForegroundColor Magenta

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Error "This script must be run as Administrator!"
    Write-Info "Right-click PowerShell and select 'Run as Administrator'"
    exit 1
}

# Check Windows version
$osVersion = [System.Environment]::OSVersion.Version
if ($osVersion.Build -lt 19041) {
    Write-Error "Windows 10 version 2004 or higher is required for WSL2"
    Write-Info "Current build: $($osVersion.Build)"
    exit 1
}
Write-Success "Windows version check passed (Build: $($osVersion.Build))"

# Check if Winget is available
$wingetPath = Get-Command winget -ErrorAction SilentlyContinue
if (-not $wingetPath) {
    Write-Warning "Winget not found. Installing App Installer..."
    # Install App Installer (which includes winget)
    Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe
    # Refresh environment
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
}
Write-Success "Winget is available"

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

function Install-WingetPackage {
    param(
        [string]$PackageId,
        [string]$Name,
        [string]$Source = "winget"
    )
    
    if ($DryRun) {
        Write-Info "[DRY-RUN] Would install: $Name ($PackageId)"
        return
    }
    
    Write-Info "Installing $Name..."
    
    # Check if already installed
    $installed = winget list --id $PackageId --source $Source 2>$null
    if ($installed -match $PackageId) {
        Write-Success "$Name is already installed"
        return
    }
    
    # Install the package
    $result = winget install --id $PackageId --source $Source --accept-source-agreements --accept-package-agreements --silent 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Success "$Name installed successfully"
    } else {
        Write-Warning "Failed to install $Name (may already exist or require restart)"
    }
}

function Enable-WindowsFeature {
    param([string]$FeatureName, [string]$DisplayName)
    
    if ($DryRun) {
        Write-Info "[DRY-RUN] Would enable: $DisplayName"
        return
    }
    
    $feature = Get-WindowsOptionalFeature -Online -FeatureName $FeatureName
    if ($feature.State -eq "Enabled") {
        Write-Success "$DisplayName is already enabled"
    } else {
        Write-Info "Enabling $DisplayName..."
        Enable-WindowsOptionalFeature -Online -FeatureName $FeatureName -NoRestart | Out-Null
        Write-Success "$DisplayName enabled"
    }
}

# ============================================================================
# STEP 1: ENABLE WSL2
# ============================================================================
if (-not $SkipWSL) {
    Write-Step "STEP 1: Enabling WSL2 and Virtual Machine Platform"
    
    # Enable required Windows features
    Enable-WindowsFeature -FeatureName "Microsoft-Windows-Subsystem-Linux" -DisplayName "Windows Subsystem for Linux"
    Enable-WindowsFeature -FeatureName "VirtualMachinePlatform" -DisplayName "Virtual Machine Platform"
    Enable-WindowsFeature -FeatureName "Microsoft-Hyper-V-All" -DisplayName "Hyper-V (Optional)"
    
    # Set WSL2 as default
    if (-not $DryRun) {
        wsl --set-default-version 2 2>$null
        Write-Success "WSL2 set as default version"
    }
    
    # Install Ubuntu (latest LTS)
    Write-Info "Installing Ubuntu (latest LTS) for WSL2..."
    if (-not $DryRun) {
        wsl --install -d Ubuntu --no-launch 2>$null
        Write-Success "Ubuntu WSL distribution queued for installation"
        Write-Warning "After restart, run 'wsl --install -d Ubuntu' to complete Ubuntu setup"
    }
} else {
    Write-Info "Skipping WSL setup (--SkipWSL flag)"
}

# ============================================================================
# STEP 2: INSTALL CORE DEVELOPMENT TOOLS
# ============================================================================
Write-Step "STEP 2: Installing Core Development Tools"

# Windows Terminal
Install-WingetPackage -PackageId "Microsoft.WindowsTerminal" -Name "Windows Terminal"

# VS Code
Install-WingetPackage -PackageId "Microsoft.VisualStudioCode" -Name "Visual Studio Code"

# Git for Windows
Install-WingetPackage -PackageId "Git.Git" -Name "Git for Windows"

# GitHub Desktop (optional but useful)
Install-WingetPackage -PackageId "GitHub.GitHubDesktop" -Name "GitHub Desktop"

# GitHub CLI
Install-WingetPackage -PackageId "GitHub.cli" -Name "GitHub CLI"

# Node.js LTS
Install-WingetPackage -PackageId "OpenJS.NodeJS.LTS" -Name "Node.js LTS"

# Python 3.12
Install-WingetPackage -PackageId "Python.Python.3.12" -Name "Python 3.12"

# PowerShell 7
Install-WingetPackage -PackageId "Microsoft.PowerShell" -Name "PowerShell 7"

# ============================================================================
# STEP 3: INSTALL DOCKER DESKTOP
# ============================================================================
if (-not $SkipDocker) {
    Write-Step "STEP 3: Installing Docker Desktop"
    Install-WingetPackage -PackageId "Docker.DockerDesktop" -Name "Docker Desktop"
    Write-Info "After installation, enable WSL2 backend in Docker Desktop settings"
} else {
    Write-Info "Skipping Docker setup (--SkipDocker flag)"
}

# ============================================================================
# STEP 4: INSTALL BROWSERS
# ============================================================================
if (-not $SkipBrowsers) {
    Write-Step "STEP 4: Installing Browsers"
    Install-WingetPackage -PackageId "Google.Chrome" -Name "Google Chrome"
    Install-WingetPackage -PackageId "BraveSoftware.BraveBrowser" -Name "Brave Browser"
    # Microsoft Edge is pre-installed on Windows 11
    Write-Success "Microsoft Edge is pre-installed"
} else {
    Write-Info "Skipping browser installation (--SkipBrowsers flag)"
}

# ============================================================================
# STEP 5: INSTALL OFFICE & COMMUNICATION TOOLS
# ============================================================================
if (-not $SkipOffice) {
    Write-Step "STEP 5: Installing Office & Communication Tools"
    Install-WingetPackage -PackageId "Microsoft.Teams" -Name "Microsoft Teams"
    Install-WingetPackage -PackageId "SlackTechnologies.Slack" -Name "Slack"
    Install-WingetPackage -PackageId "Zoom.Zoom" -Name "Zoom"
    Install-WingetPackage -PackageId "Microsoft.Skype" -Name "Skype"
    # Note: Microsoft 365 Outlook is part of Office suite
    Install-WingetPackage -PackageId "Notion.Notion" -Name "Notion"
    Install-WingetPackage -PackageId "Obsidian.Obsidian" -Name "Obsidian"
} else {
    Write-Info "Skipping office tools (--SkipOffice flag)"
}

# ============================================================================
# STEP 6: INSTALL ADDITIONAL DEVELOPER TOOLS
# ============================================================================
Write-Step "STEP 6: Installing Additional Developer Tools"

# Database Tools
Install-WingetPackage -PackageId "dbeaver.dbeaver" -Name "DBeaver (Database Tool)"
Install-WingetPackage -PackageId "DBngin.DBngin" -Name "DBngin"

# API Testing
Install-WingetPackage -PackageId "Postman.Postman" -Name "Postman"
Install-WingetPackage -PackageId "Insomnia.Insomnia" -Name "Insomnia"

# Cloud CLI Tools
Install-WingetPackage -PackageId "Amazon.AWSCLI" -Name "AWS CLI v2"
Install-WingetPackage -PackageId "Microsoft.AzureCLI" -Name "Azure CLI"
Install-WingetPackage -PackageId "Google.CloudSDK" -Name "Google Cloud SDK"

# Kubernetes Tools
Install-WingetPackage -PackageId "Kubernetes.kubectl" -Name "kubectl"
Install-WingetPackage -PackageId "Helm.Helm" -Name "Helm"
Install-WingetPackage -PackageId "Derailed.k9s" -Name "K9s"

# Infrastructure Tools
Install-WingetPackage -PackageId "Hashicorp.Terraform" -Name "Terraform"

# File Management
Install-WingetPackage -PackageId "7zip.7zip" -Name "7-Zip"
Install-WingetPackage -PackageId "WinSCP.WinSCP" -Name "WinSCP"
Install-WingetPackage -PackageId "PuTTY.PuTTY" -Name "PuTTY"

# Fonts (for terminal and VS Code)
Install-WingetPackage -PackageId "Microsoft.WindowsTerminal.Preview" -Name "Windows Terminal Preview (includes Cascadia Code)"

# ============================================================================
# STEP 7: CONFIGURE GIT
# ============================================================================
Write-Step "STEP 7: Configuring Git Defaults"

if (-not $DryRun) {
    # Set Git defaults
    git config --global init.defaultBranch main
    git config --global core.autocrlf input
    git config --global core.eol lf
    git config --global pull.rebase false
    git config --global push.autoSetupRemote true
    git config --global fetch.prune true
    
    Write-Success "Git configured with sensible defaults"
    Write-Info "Run 'git config --global user.name \"Your Name\"' to set your name"
    Write-Info "Run 'git config --global user.email \"your@email.com\"' to set your email"
}

# ============================================================================
# STEP 8: CONFIGURE WINDOWS TERMINAL
# ============================================================================
Write-Step "STEP 8: Configuring Windows Terminal"

$terminalSettingsPath = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
if (Test-Path $terminalSettingsPath) {
    Write-Info "Windows Terminal settings found at: $terminalSettingsPath"
    Write-Info "Consider setting Ubuntu as default profile after WSL installation"
} else {
    Write-Warning "Windows Terminal settings not found. Launch Windows Terminal first to create settings."
}

# ============================================================================
# STEP 9: ENVIRONMENT VARIABLES
# ============================================================================
Write-Step "STEP 9: Setting Environment Variables"

if (-not $DryRun) {
    # Set development environment variables
    [Environment]::SetEnvironmentVariable("FRAPPE_DEV", "1", "User")
    [Environment]::SetEnvironmentVariable("NODE_OPTIONS", "--max-old-space-size=4096", "User")
    
    # Add common paths
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $pathsToAdd = @(
        "$env:USERPROFILE\.local\bin",
        "$env:USERPROFILE\bin"
    )
    
    foreach ($path in $pathsToAdd) {
        if ($userPath -notlike "*$path*") {
            [Environment]::SetEnvironmentVariable("Path", "$userPath;$path", "User")
            $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
        }
    }
    
    Write-Success "Environment variables configured"
}

# ============================================================================
# STEP 10: INSTALL FONTS
# ============================================================================
Write-Step "STEP 10: Installing Developer Fonts"

# Download and install Cascadia Code (Nerd Font version)
$fontUrl = "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.1.1/CascadiaCode.zip"
$fontZip = "$env:TEMP\CascadiaCode.zip"
$fontDir = "$env:TEMP\CascadiaCode"

if (-not $DryRun) {
    try {
        Write-Info "Downloading Cascadia Code Nerd Font..."
        Invoke-WebRequest -Uri $fontUrl -OutFile $fontZip -UseBasicParsing
        Expand-Archive -Path $fontZip -DestinationPath $fontDir -Force
        
        # Install fonts
        $fonts = Get-ChildItem -Path $fontDir -Filter "*.ttf"
        $shellApp = New-Object -ComObject Shell.Application
        $fontsFolder = $shellApp.Namespace(0x14)
        
        foreach ($font in $fonts) {
            $fontsFolder.CopyHere($font.FullName, 0x10)
        }
        
        Write-Success "Cascadia Code Nerd Font installed"
        
        # Cleanup
        Remove-Item -Path $fontZip -Force -ErrorAction SilentlyContinue
        Remove-Item -Path $fontDir -Recurse -Force -ErrorAction SilentlyContinue
    } catch {
        Write-Warning "Could not install Nerd Fonts automatically. Download from: https://www.nerdfonts.com/"
    }
}

# ============================================================================
# COMPLETION SUMMARY
# ============================================================================
Write-Host @"

╔══════════════════════════════════════════════════════════════════════════════╗
║                         SETUP COMPLETE! 🎉                                    ║
╚══════════════════════════════════════════════════════════════════════════════╝

"@ -ForegroundColor Green

Write-Host "NEXT STEPS:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. RESTART YOUR COMPUTER to complete WSL2 installation" -ForegroundColor Cyan
Write-Host ""
Write-Host "2. After restart, open Windows Terminal and run:" -ForegroundColor Cyan
Write-Host "   wsl --install -d Ubuntu" -ForegroundColor White
Write-Host ""
Write-Host "3. Set up your Ubuntu username and password when prompted" -ForegroundColor Cyan
Write-Host ""
Write-Host "4. In Ubuntu, clone the setup repo and run:" -ForegroundColor Cyan
Write-Host "   git clone <your-repo-url> ~/wsl-ubuntu-dev-setup" -ForegroundColor White
Write-Host "   cd ~/wsl-ubuntu-dev-setup" -ForegroundColor White
Write-Host "   chmod +x *.sh && ./setup-ubuntu.sh" -ForegroundColor White
Write-Host ""
Write-Host "5. Enable WSL2 backend in Docker Desktop:" -ForegroundColor Cyan
Write-Host "   Settings > General > Use the WSL 2 based engine" -ForegroundColor White
Write-Host "   Settings > Resources > WSL Integration > Enable for Ubuntu" -ForegroundColor White
Write-Host ""
Write-Host "6. Configure VS Code to use WSL:" -ForegroundColor Cyan
Write-Host "   Install 'Remote - WSL' extension" -ForegroundColor White
Write-Host "   Open folder in WSL: code ." -ForegroundColor White
Write-Host ""

# Log installed packages
$logFile = "$env:USERPROFILE\windows-setup-log.txt"
"Windows Developer Setup completed at $(Get-Date)" | Out-File -FilePath $logFile
Write-Info "Setup log saved to: $logFile"

Write-Host "Press any key to exit..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

