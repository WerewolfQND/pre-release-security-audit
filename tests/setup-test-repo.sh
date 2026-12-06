#!/usr/bin/env bash
# Creates a standalone copy of the test project with its own git history,
# including a secret that was committed and later "deleted".
# Usage: ./setup-test-repo.sh <target-folder>
set -euo pipefail
TARGET="${1:?Usage: ./setup-test-repo.sh <target-folder>}"
SRC="$(cd "$(dirname "$0")/vulnerable-arcade" && pwd)"
if [ -e "$TARGET" ]; then echo "Target already exists: $TARGET"; exit 1; fi
mkdir -p "$TARGET"
cp -R "$SRC"/. "$TARGET"/
cd "$TARGET"
git init -q
git config user.name "Test Fixture"
git config user.email "fixture@example.invalid"
mv .env /tmp/va-env.$$
git add -A && git commit -qm "Initial game and leaderboard API"
cat > server/config.local.js <<'JS'
// local deploy config (fake values)
module.exports = { deployToken: 'dpl_TESTONLY_5c4b3a2918f7e6d5', dbPassword: 'hunter2-test-only' };
JS
git add -A && git commit -qm "Add deploy config"
git rm -q server/config.local.js && git commit -qm "Remove deploy config"
mv /tmp/va-env.$$ .env
git add -A && git commit -qm "Add AI coach and env file"
echo "Test repository ready: $TARGET"
