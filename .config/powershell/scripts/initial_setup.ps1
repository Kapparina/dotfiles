Write-Host "=== Redirecting profile... ==="
@'
$PROFILE = "$HOME\.config\powershell\Microsoft.PowerShell_profile.ps1"
. $PROFILE
'@ | Out-File $PROFILE

Write-Host "=== Deprecating existing .config... === "
$configPath = "$HOME\.config"
$dotfilesConfigPath = "$HOME\dotfiles\.config"
Rename-Item $configPath "${configPath}_old"
try {
    New-Item -ItemType SymbolicLink -Path $configPath -Target $dotfilesConfigPath -ErrorAction Stop | Out-Null
    Write-Host "Created symlink."
} catch {
    New-Item -Type Junction -Path $configPath -Target $dotfilesConfigPath | Out-Null
    Write-Host "Symlink failed, created junction instead."
}

Write-Host "=== Setting up Scoop... ==="
$scoopScriptPath = Join-Path $configPath -ChildPath "powershell" | Join-Path -ChildPath "scripts" | Join-Path -ChildPath "scoop" | Join-Path -ChildPath "scoop_setup.ps1"
& $scoopScriptPath
