$ErrorActionPreference = 'Stop'

$repository = 'https://github.com/smart-splits-nvim/backend-wezterm.git'
$destination = Join-Path $PSScriptRoot 'smart-splits-backend-wezterm'

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'Git is required to install or update the plugin.'
}

if (Test-Path -LiteralPath $destination) {
    if (-not (Test-Path -LiteralPath (Join-Path $destination '.git'))) {
        throw "Destination exists but is not a Git repository: $destination"
    }

    Write-Host "Updating plugin: $destination"

    git -C $destination pull --ff-only

    if ($LASTEXITCODE -ne 0) {
        throw 'Plugin update failed.'
    }
} else {
    Write-Host "Installing plugin: $destination"

    git clone -- $repository $destination

    if ($LASTEXITCODE -ne 0) {
        throw 'Plugin installation failed.'
    }
}

Write-Host 'Plugin is up to date.'
