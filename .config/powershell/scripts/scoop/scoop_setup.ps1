[CmdletBinding()]
param(
    [switch]$Work
)

Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force

function CheckAndThrow {
    param(
        [Parameter(Mandatory)]
        [string]$lastResult
    )

    if ($LASTEXITCODE -ne 0 -or ($lastResult -match "\bERROR\b")) {
        throw ($lastResult -join "`n")
    }
}

if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
    $scoopFile = [NullString]
    if ($Work) {
        $scoopFile = Join-Path $PSScriptRoot "scoopfile_work.json"
    } else {
        $scoopFile = Join-Path $PSScriptRoot "scoopfile.json"
    }
    try {
        Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression -ErrorAction Stop
        CheckAndThrow (scoop install git aria2 2>&1)
        if (Test-Path $scoopFile) {
            CheckAndThrow (scoop import $scoopFile 2>&1
        }
    } catch {
        Write-Error "Error setting up Scoop: $_"
    }
}

