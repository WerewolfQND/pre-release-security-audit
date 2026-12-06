# Creates a standalone copy of the test project with its own git history,
# including a secret that was committed and later "deleted".
# Usage: .\setup-test-repo.ps1 -Target C:\path\to\vulnerable-arcade-test
param([Parameter(Mandatory = $true)][string]$Target)
$ErrorActionPreference = 'Stop'
$Src = Join-Path $PSScriptRoot 'vulnerable-arcade'
if (Test-Path $Target) { throw "Target already exists: $Target" }
New-Item -ItemType Directory -Path $Target | Out-Null
Copy-Item -Path (Join-Path $Src '*') -Destination $Target -Recurse -Force
Copy-Item -Path (Join-Path $Src '.env') -Destination $Target -Force
Set-Location $Target
$envBackup = Join-Path $env:TEMP ("va-env-" + [guid]::NewGuid())
Move-Item .env $envBackup
git init -q
git config user.name "Test Fixture"
git config user.email "fixture@example.invalid"
git add -A; git commit -qm "Initial game and leaderboard API"
@"
// local deploy config (fake values)
module.exports = { deployToken: 'dpl_TESTONLY_5c4b3a2918f7e6d5', dbPassword: 'hunter2-test-only' };
"@ | Set-Content -Encoding utf8 server/config.local.js
git add -A; git commit -qm "Add deploy config"
git rm -q server/config.local.js; git commit -qm "Remove deploy config"
Move-Item $envBackup .env
git add -A; git commit -qm "Add AI coach and env file"
Write-Host "Test repository ready: $Target"
