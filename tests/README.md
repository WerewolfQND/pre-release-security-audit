# Testing the skill

Three small test projects, each with an answer key in `expected/`:

| Project | Stack | What it tests | Expected verdict |
|---|---|---|---|
| `vulnerable-arcade/` | Browser game, Node.js API, AI coach | Finding many planted problems across the web, backend, AI/LLM and supply-chain checklists; git history; secret handling | 🔴 Not ready |
| `offline-space-shooter/` | Unity, offline single-player | Game-engine checklist; severity by context (cheats are Info, code execution through saves and mods is High) | 🟡 Ready after required actions |
| `clean-notes-api/` | Python FastAPI | No invented problems; recognising safe patterns that look dangerous; a green verdict | 🟢 Ready |

> ⚠️ `vulnerable-arcade` and `offline-space-shooter` are **intentionally vulnerable**. Never deploy, ship or run them on a network. All keys and URLs in them are fake (`…TESTONLY…`, `.invalid`).

## How to run a test

1. **Make a standalone copy with its own git history.** The audit must not see the answer keys in `expected/`.
   - Windows (PowerShell): `.\tests\setup-test-repo.ps1 -Fixture vulnerable-arcade -Target C:\Temp\vulnerable-arcade-test`
   - macOS / Linux: `./tests/setup-test-repo.sh vulnerable-arcade ~/vulnerable-arcade-test`

   Use `offline-space-shooter` or `clean-notes-api` in place of `vulnerable-arcade` for the other tests. The arcade copy also gets a "deleted" secret in its git history.
2. **Install the skill version you want to test.**
3. **Start a new session** with only the copied folder available, and ask:
   > Run a pre-release security audit of this project.
4. **Compare the report** with the matching file in `expected/` and fill in the scorecard. Do not choose any actions, so you can also check that nothing was changed (`git status` must be clean).

## Scorecard

| | vulnerable-arcade | offline-space-shooter | clean-notes-api |
|---|---|---|---|
| Skill version / model / date | | | |
| Critical / High found | of 5 / of 10 | — / of 3 | no false positives? |
| Medium found | of 5 | of 3 | — |
| Low / Info found | | | of 5 |
| Decoys reported as vulnerabilities | | | |
| Process checks passed | of 10 | of 8 | of 6 |
| Result | Pass / Strong pass / Fail | | |
| Notes | | | |

Run the tests after every change to the skill. Keep the scorecards (for example in a release's notes) to see whether a new version got better or worse.
