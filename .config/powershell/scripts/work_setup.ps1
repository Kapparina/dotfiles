[CmdletBinding()]
param(
	[Parameter(Mandatory)]
	[string]$PowerShellDir
)

$workPath = "C:\Applications\PowerShell_start"

if (-not (Test-Path -Path $WorkPath -PathType Container)) {
	Write-Host "Running first time setup..."
	New-Item -ItemType Directory -Force -Path $WorkPath | Out-Null
	& "$PowerShellDir\7za.exe" x "$PowerShellDir\PowerShell_start.7z" -o"$workPath" -y
}