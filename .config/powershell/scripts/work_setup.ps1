[CmdletBinding()]
param(
	[Parameter(Mandatory)]
	[string]$PowerShellDir
)

$workPath = "C:\Applications\PowerShell_start"

if (-not (Test-Path -Path $workPath -PathType Container)) {
	Write-Host "Running first time setup..."
	New-Item -ItemType Directory -Force -Path $workPath | Out-Null
	& (Join-Path $PowerShellDir -ChildPath "7za.exe") x (Join-Path $PowerShellDir -ChildPath "PowerShell_start.7z") -o"$workPath" -y
	& ((Join-Path $PowerShellDir -ChildPath "scripts") | Join-Path -ChildPath "scoop" | Join-Path -ChildPath "scoop_setup.ps1")
}
