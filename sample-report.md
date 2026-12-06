# Security audit: NebulaDash · 2026-12-06

> Example report for a fictional project, made to show the report format. File names, findings and keys are invented.

**Verdict:** 🔴 Not ready
A live admin key is in the public git history, and player names can run scripts in other players' browsers.

**Context:** browser arcade game with a public online leaderboard (Node.js/Express API, PostgreSQL), hosted publicly; no payments or accounts beyond a nickname (confirmed)
**Scope:** standard, whole repository and git history (all branches), read-only, nothing changed

| 🔴 Critical | 🟠 High | 🟡 Medium | 🔵 Low | ⚪ Info |
|:-:|:-:|:-:|:-:|:-:|
| 1 | 1 | 1 | 2 | 1 |

## Actions

### Required before release
| # | Action | Fixes | Effort | Who |
|---|---|---|---|---|
| 1 | Revoke the leaked admin key and create a new one in the hosting dashboard | C1 | S | You |
| 2 | Move the admin key to an environment variable and remove the old one from git history | C1 | M | Claude |
| 3 | Render player names with `textContent` instead of `innerHTML` and limit names to 3–16 safe characters on the server | H1 | S | Claude |

### Recommended
| # | Action | Fixes | Effort | Who |
|---|---|---|---|---|
| 4 | Check submitted scores on the server (max score per second of play, signed session start) | M1 | M | Claude |
| 5 | Stop publishing source maps in the production build | L1 | S | Claude |

### Optional
| # | Action | Fixes | Effort | Who |
|---|---|---|---|---|
| 6 | Add a strict Content-Security-Policy header on the hosting side | L2 | S | Claude |

### Your decisions
| # | Question | Options | Recommendation |
|---|---|---|---|
| D1 | Keep the `?debug=1` overlay in the public build? | A: remove · B: keep | A, because players use it to see hidden spawn timers |

## Next step
**Which actions should I do now?** Reply with numbers (for example `2, 3`), `all required`, `all` or `none`, and answer D1 in the same message.

## Findings

### 🔴 C1 · Admin API key in public git history
**In plain words:** anyone who opens the repository can find a key that lets them delete or rewrite the leaderboard.
- **Where:** `server/config.js:4` in commit `a1b2c3d` (removed in `d4e5f6a`, still in history). Key: `adm_9f3c…`
- **Risk:** the repository is public; the key still works against `/api/admin/*`.
- **Fix:** revoke and replace the key (action 1), read it from `process.env.ADMIN_KEY` and rewrite history (action 2). Deleting it from the code is not enough.
- **Confidence:** confirmed

### 🟠 H1 · Stored XSS through player names
**In plain words:** a player can pick a "name" that runs code in the browser of everyone who opens the leaderboard.
- **Where:** `client/leaderboard.js:58` (`row.innerHTML = name`), `server/routes/scores.js:21` (no validation)
- **Risk:** the attacker's script runs for every visitor and can redirect them or change the page.
- **Fix:** action 3.
- **Confidence:** confirmed

### 🟡 M1 · Leaderboard trusts the score sent by the browser
**In plain words:** anyone can post a fake record from the browser console.
- **Where:** `server/routes/scores.js:15`
- **Risk:** the leaderboard loses its value; no harm to players' machines.
- **Fix:** action 4.
- **Confidence:** confirmed

### 🔵 L1 · Source maps published in production
**In plain words:** the full original source code can be downloaded from the live site.
- **Where:** `vite.config.js:12` (`build.sourcemap: true`)
- **Fix:** action 5.
- **Confidence:** confirmed

### 🔵 L2 · No Content-Security-Policy
**In plain words:** the browser has no extra safety net if an XSS bug slips in again.
- **Where:** hosting configuration, `client/index.html`
- **Fix:** action 6.
- **Confidence:** confirmed

### ⚪ I1 · Debug overlay reachable with `?debug=1`. Decision D1.

## Checked and clean
| Area | Result |
|---|---|
| Secrets in current code | ✅ none besides C1 in history |
| SQL injection | ✅ all queries parameterized |
| Dependencies (`npm audit`, `osv-scanner`) | ✅ no known vulnerabilities |
| CORS | ✅ limited to the game's domain |
| TLS | ✅ handled by the host; TLS 1.3 with hybrid post-quantum key exchange |

## Not applicable
- Payments and accounts: none in this project.
- Mobile and AI/LLM checklists: not used by this stack.

## Dismissed findings
- `eval` in `tools/build-icons.js`: build-time script on the developer's machine with a fixed input file.

## Sources (checked 2026-12-06)
- OWASP Top 10:2025: categories for the web checklist.
- OWASP Cross Site Scripting Prevention Cheat Sheet: fix for H1.
- No difference between current guidance and the skill's checklist.

## Limits
- Static analysis only; the game and API were not run.
- Hosting dashboard settings were not visible.
