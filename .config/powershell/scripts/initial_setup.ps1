Write-Host "=== Setting up .config... ===" -ForegroundColor Cyan
$configPath = "$HOME\.config"
$dotfilesConfigPath = "$HOME\dotfiles\.config"

function Create-ConfigLink {
    Write-Host "=== Creating new .config... === " -ForegroundColor Yellow
    try {
        New-Item -ItemType SymbolicLink -Path $configPath -Target $dotfilesConfigPath -ErrorAction Stop | Out-Null
        Write-Host "Created symlink."
    } catch {
        New-Item -Type Junction -Path $configPath -Target $dotfilesConfigPath | Out-Null
        Write-Host "Symlink failed, created junction instead."
    }
}
function Deprecate-ExistingConfig {
    Write-Host "=== Deprecating existing .config... === " -ForegroundColor Yellow
    Rename-Item $configPath "${configPath}_$(Get-Date -Format "yyyyMMddHHmmss")" -ErrorAction Stop
}
function Reconfigure-ExistingConfig {
    Deprecate-ExistingConfig
    Create-ConfigLink
}

$existingConfig = Get-Item -Path $configPath -ErrorAction SilentlyContinue
if (-not $existingConfig) {
    Write-Host "No pre-existing .config present..."
    Create-ConfigLink
} else {
    Write-Host "Pre-existing config exists..."
    if ($existingConfig.LinkType) {
        $resolvedTarget = (Resolve-Path $existingConfig.Target -ErrorAction SilentlyContinue).Path
        if ($dotfilesConfigPath -eq $resolvedTarget) {
            Write-Host ".config already configured via a $($existingConfig.LinkType) to the correct location."
        } else {
            Reconfigure-ExistingConfig
        }
    } else {
        Reconfigure-ExistingConfig
    }
}

Write-Host "=== Redirecting profile... ===" -ForegroundColor Yellow
@'
$PROFILE = "$HOME\.config\powershell\Microsoft.PowerShell_profile.ps1"
. $PROFILE
'@ | Out-File $PROFILE

Write-Host "DONE!" -ForegroundColor Green
