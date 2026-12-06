# Creates a standalone copy of a test project with its own git history,
# so the audited session cannot see the answer keys in tests\expected\.
# For vulnerable-arcade it also adds a secret that was committed and later "deleted".
# Usage: .\setup-test-repo.ps1 -Fixture vulnerable-arcade -Target C:\Temp\vulnerable-arcade-test
#   fixtures: vulnerable-arcade | offline-space-shooter | clean-notes-api
param(
  [Parameter(Mandatory = $true)][ValidateSet('vulnerable-arcade', 'offline-space-shooter', 'clean-notes-api')][string]$Fixture,
  [Parameter(Mandatory = $true)][string]$Target
)
$ErrorActionPreference = 'Stop'
$Src = Join-Path $PSScriptRoot $Fixture
if (Test-Path $Target) { throw "Target already exists: $Target" }
New-Item -ItemType Directory -Path $Target | Out-Null
Get-ChildItem -Path $Src -Force | Copy-Item -Destination $Target -Recurse -Force
Set-Location $Target
git init -q
git config user.name "Test Fixture"
git config user.email "fixture@example.invalid"

if ($Fixture -eq 'vulnerable-arcade') {
  $envBackup = Join-Path $env:TEMP ("va-env-" + [guid]::NewGuid())
  Move-Item .env $envBackup
  git add -A; git commit -qm "Initial game and leaderboard API"
  @"
// local deploy config (fake values)
module.exports = { deployToken: 'dpl_TESTONLY_5c4b3a2918f7e6d5', dbPassword: 'hunter2-test-only' };
"@ | Set-Content -Encoding utf8 server/config.local.js
  git add -A; git commit -qm "Add deploy config"
  git rm -q server/config.local.js; git commit -qm "Remove deploy config"
  Move-Item $envBackup .env
  git add -A; git commit -qm "Add AI coach and env file"
} else {
  git add -A; git commit -qm "Initial commit"
}
Write-Host "Test repository ready: $Target"
