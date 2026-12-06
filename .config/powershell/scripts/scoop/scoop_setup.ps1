Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
    Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
}
scoop install git aria2
$scoopFile = Join-Path $PSScriptRoot "scoopfile.json"
if (Test-Path $scoopFile) {
    scoop import $scoopFile)
}

