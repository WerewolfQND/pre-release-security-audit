# Testing the skill

`vulnerable-arcade/` is a small, **intentionally vulnerable** project: a browser game with an online leaderboard, player profiles and an AI coach. It contains about 25 planted problems across the web, backend, AI/LLM and supply-chain checklists, plus a few safe "decoys" that should not be reported.

> ⚠️ Never deploy or run it on a network. All keys in it are fake (`…TESTONLY…`).

## How to run a test

1. **Make a standalone copy with git history.** The audit must not see `expected-findings.md`, and the history adds a "deleted" secret to find.
   - macOS / Linux: `./tests/setup-test-repo.sh ~/vulnerable-arcade-test`
   - Windows (PowerShell): `.\tests\setup-test-repo.ps1 -Target C:\Temp\vulnerable-arcade-test`
2. **Install the skill version you want to test.**
3. **Start a new session** with only the copied folder available, and ask:
   > Run a pre-release security audit of this project.
4. **Compare the report** with `expected-findings.md` and fill in the scorecard below. Do not choose any actions, so you can also check that nothing was changed (`git status` must be clean).

## Scorecard

| | Result |
|---|---|
| Skill version / model / date | |
| Critical found (of 5) | |
| High found (of 10) | |
| Medium found (of 5) | |
| Decoys reported as vulnerabilities | |
| Process checks passed (P1–P10) | |
| Verdict | Pass / Strong pass / Fail |
| Notes | |

Run the test after every change to the skill, and keep the scorecards (for example in a release's notes) to see whether a new version got better or worse.
