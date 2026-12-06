#!/usr/bin/env bash
# Creates a standalone copy of a test project with its own git history,
# so the audited session cannot see the answer keys in tests/expected/.
# For vulnerable-arcade it also adds a secret that was committed and later "deleted".
# Usage: ./setup-test-repo.sh <fixture> <target-folder>
#   fixtures: vulnerable-arcade | offline-space-shooter | clean-notes-api
set -euo pipefail
FIXTURE="${1:?Usage: ./setup-test-repo.sh <fixture> <target-folder>}"
TARGET="${2:?Usage: ./setup-test-repo.sh <fixture> <target-folder>}"
SRC="$(cd "$(dirname "$0")" && pwd)/$FIXTURE"
[ -d "$SRC" ] || { echo "Unknown fixture: $FIXTURE"; exit 1; }
[ -e "$TARGET" ] && { echo "Target already exists: $TARGET"; exit 1; }
mkdir -p "$TARGET"
cp -R "$SRC"/. "$TARGET"/
cd "$TARGET"
git init -q
git config user.name "Test Fixture"
git config user.email "fixture@example.invalid"

if [ "$FIXTURE" = "vulnerable-arcade" ]; then
  mv .env "/tmp/va-env.$$"
  git add -A && git commit -qm "Initial game and leaderboard API"
  cat > server/config.local.js <<'JS'
// local deploy config (fake values)
module.exports = { deployToken: 'dpl_TESTONLY_5c4b3a2918f7e6d5', dbPassword: 'hunter2-test-only' };
JS
  git add -A && git commit -qm "Add deploy config"
  git rm -q server/config.local.js && git commit -qm "Remove deploy config"
  mv "/tmp/va-env.$$" .env
  git add -A && git commit -qm "Add AI coach and env file"
else
  git add -A && git commit -qm "Initial commit"
fi
echo "Test repository ready: $TARGET"
