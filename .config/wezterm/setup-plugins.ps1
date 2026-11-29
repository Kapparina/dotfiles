# Run from any directory: pwsh -File ./setup-plugins.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$plugins = Join-Path $root 'plugins'
New-Item -ItemType Directory -Force -Path $plugins | Out-Null
$destination = Join-Path $plugins 'smart-splits-backend-wezterm'
if (Test-Path -LiteralPath $destination) {
    Write-Host "Already present: $destination"
    exit 0
}
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'Git is required to install the optional local plugin.'
}
git clone -- https://github.com/smart-splits-nvim/backend-wezterm.git $destination
if ($LASTEXITCODE -ne 0) { throw 'Plugin clone failed.' }
Write-Host "Installed optional plugin alongside your config: $destination"
