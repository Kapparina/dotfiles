$desired = "$HOME\.config"
$current = [Environment]::GetEnvironmentVariable("XDG_CONFIG_HOME", "User")

if ($current -ne $desired) {
    [Environment]::SetEnvironmentVariable("XDG_CONFIG_HOME", $desired, "User")
    Write-Host "XDG_CONFIG_HOME updated: '$current' -> '$desired'"
}
