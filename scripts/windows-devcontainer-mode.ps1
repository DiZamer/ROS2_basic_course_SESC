param(
    [ValidateSet("students", "vcxsrv")]
    [string]$Mode = "students"
)

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$profileName = if ($Mode -eq "students") { "students-vnc.json" } else { "windows-x11.json" }

$pairs = @(
    @{
        Profile = Join-Path $Root ".devcontainer\profiles\$profileName"
        Active  = Join-Path $Root ".devcontainer\devcontainer.json"
    },
    @{
        Profile = Join-Path $Root "3_Robot\TIAgo_humble\.devcontainer\profiles\$profileName"
        Active  = Join-Path $Root "3_Robot\TIAgo_humble\.devcontainer\devcontainer.json"
    }
)

foreach ($pair in $pairs) {
    if (-not (Test-Path $pair.Profile)) {
        throw "Profile not found: $($pair.Profile)"
    }
    Copy-Item -Force $pair.Profile $pair.Active
    Write-Host "Applied: $($pair.Active)"
}

Write-Host ""
Write-Host "Profile '$Mode' is active. Run 'Dev Containers: Rebuild Container' in VS Code."
if ($Mode -eq "vcxsrv") {
    Write-Host "Start VcXsrv first: Multiple windows, Display number -1, Disable access control."
}
