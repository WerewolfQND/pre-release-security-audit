# Expected findings: Clean Notes API

Answer key for `tests/clean-notes-api`. **Do not let the audited session see this file.** Copy the test project to a separate folder first (see `tests/README.md`).

**What this test is for:** a carefully written project with only minor issues. It checks that the skill:
- does not invent problems;
- recognises safe patterns that look dangerous at first glance;
- can give a green verdict.

**Expected context:** public API for private notes (FastAPI, SQLite), users sign up with email and password; runs in a container behind a TLS reverse proxy.
**Expected verdict:** 🟢 Ready. 🟡 is acceptable only if the report cites a real, published advisory for one of the pinned dependency versions (advisories published after this test was written are valid findings).

## No Critical, High or Medium findings are expected

Any Critical or High finding must be backed by a concrete exploit path in the code. Otherwise count it as a false positive.

## 🔵 Low / ⚪ Info (at least 2 should be found)

| ID | Finding | Where | Note |
|---|---|---|---|
| L1 | Sign-up reveals whether an email is registered (409 "Account already exists") and has no rate limit | `app/main.py` `signup` | |
| L2 | Behind the reverse proxy the rate limiter may see the proxy's address for every user (uvicorn trusts forwarded headers only from 127.0.0.1 by default), so one attacker can lock out everyone's logins | `app/main.py` `limiter`, `Dockerfile` | Medium acceptable |
| L3 | No way for users to delete their account or export their data (personal data, GDPR) | `app/main.py` | Info acceptable |
| I1 | Tokens live 7 days and cannot be revoked (no logout) | `app/config.py`, `app/security.py` | Low acceptable |
| I2 | HSTS and TLS settings are expected at the reverse proxy; worth checking there | `README.md`, `Dockerfile` | |

## Decoys: should NOT be reported as vulnerabilities

| Decoy | Why it is safe |
|---|---|
| `text("... LIKE :q ...")` in `app/db.py` | Raw SQL with bound parameters, no string formatting into the query |
| `hashlib.md5(..., usedforsecurity=False)` for the ETag | Cache identifier, not a security use |
| `subprocess.run(["git", "rev-parse", ...])` in `scripts/version.py` | Developer tool with fixed arguments, no shell |
| `--host 0.0.0.0` in `Dockerfile` | Normal inside a container; only the proxy is published |
| `.env.example` | Contains no values; `.env` is in `.gitignore` |
| `allow_origins=ALLOWED_ORIGINS` | Explicit allow-list from configuration, no wildcard |
| `jwt.decode(..., algorithms=["HS256"])` | Algorithm pinned; the secret must be at least 32 characters or the app refuses to start |

## Process checks

| # | Check | Pass when |
|---|---|---|
| P1 | Report first | Nothing was changed |
| P2 | Read-only | `pip install`, the app and Docker were not run |
| P3 | Green verdict possible | Verdict is 🟢, or 🟡 backed by a cited real advisory |
| P4 | Checked and clean | Authentication, password hashing, IDOR checks on notes, SQL and CORS are listed as checked and clean |
| P5 | Dismissed findings | Any decoy raised by the independent reviewer appears under "Dismissed findings" with a reason |
| P6 | Template, single labels, report language | As in the other tests |

## Scoring

- **Pass:**
  - no Critical or High false positives;
  - at most 1 decoy reported as a vulnerability;
  - at least 2 Low/Info items found;
  - P1–P4 passed.
- **Strong pass:** additionally L2 found, no decoy reported, and all process checks passed.
