---
name: pre-release-security-audit
description: Full security audit of a whole project before release, ending in a prioritized action list; changes code only after the user picks what to fix. Use ONLY when the user explicitly asks for a pre-release, full or release-gate security audit or check of a project.
---

# Pre-release security audit

Run only on explicit request, in any language ("run a pre-release security audit", "full security check before release", "quick security check before we ship"). Never start it on your own during normal development.

## Defaults (the user's request overrides them)

- **Report first.** Audit, write the report, then ask which actions to take. Change nothing in the project before the user chooses. Exception: the user explicitly asked to fix in the same request ("audit it and fix the critical issues"). Then fix only what they named, and still only after the report.
- **Depth: standard.**
  - *quick*: secrets, dependencies and the most dangerous patterns; one pass, no subagent.
  - *standard*: the full checklist and an independent subagent review.
  - *deep*: standard, plus every source file, git history of all branches and a second verification pass. Use it when asked. Suggest it when the project handles money, accounts or other people's personal data.
- **Read-only audit.** During the audit do not run the project, its tests, build scripts or package installs: install scripts can execute code. Read lockfiles instead.
- **Report language:** the language of the user's request, or the one they asked for.

## 1. Context

Work out from the code, and ask once only if it stays unclear:
- what the project is and where it runs (browser, desktop, mobile, server, editor tooling);
- what is exposed: internet, accounts, payments, personal data, multiplayer or leaderboards, mods or user content, AI/LLM features;
- who a realistic attacker is (remote user, other player, someone on the local network, a malicious package or file).

All severities are judged against this context. Put it in the report as one line and mark it "assumed" when it was not confirmed.

## 2. Current guidance (targeted, about 3 to 8 searches)

Your knowledge has a cutoff and this skill is a snapshot. Search only for what matters to this stack:
- the newest OWASP Top 10 list(s) that apply (Web, API, LLM, Mobile);
- security advisories from the last 12 months for the engine, runtime and framework versions in use;
- known vulnerabilities (CVE, GHSA, OSV) for the exact dependency versions found in step 3.

Prefer primary sources: standards bodies, vendors, official advisories. When current guidance differs from this skill, follow the current guidance and say so in the report. Without web search, say so; the audit then relies on the snapshot.

## 3. Inventory

List languages, frameworks, engine/runtime versions, entry points, external services, data storage, network traffic, dependencies with versions, and build and release scripts.

- Skip generated, cache, vendor and build output (`node_modules`, `dist`, `build`, `.venv`, `Library`, `Temp`, `Intermediate`, `Binaries`, `DerivedDataCache`, `Saved` and similar), but report it if any of it is committed to git.
- Note what cannot be read as text (binary assets, Blueprints, compiled DLLs) for the Limits section.
- In large projects start with the riskiest code: untrusted input, network, authentication, file and save handling, deserialization, plugin or script loading, build and release scripts.

## 4. Audit

- Load only the reference files that match the stack:
  - `references/web-frontend.md`: web pages, web apps, browser games;
  - `references/backend-api.md`: servers, APIs, databases, cloud config;
  - `references/ai-llm-apps.md`: anything that calls an LLM, runs agents, tools or MCP servers;
  - `references/game-engines.md`: Unity, Unreal, Godot and other game projects;
  - `references/mobile.md`: iOS and Android apps.
- Always apply the core checklist below.
- Use security scanners that are already installed (gitleaks, osv-scanner, npm audit, pip-audit, semgrep and similar). Do not install anything without asking.
- Check git history for secrets, and for large or sensitive files that were committed and later deleted.
- In standard and deep mode give the audit to a fresh subagent that did not write the code. Pass it the project path, the context line, the relevant checklists and the step 2 findings. If subagents are unavailable, do a separate clean pass and state in Limits that the review was not independent.

### Core checklist (every project)

- **Injection:** SQL/NoSQL, shell and subprocess, eval and dynamic code, templates, path traversal, unsafe deserialization.
- **Secrets:** keys, tokens, passwords and private keys in code, config, comments, git history and build output.
- **Authentication and access control:** missing or client-only checks, IDOR, session handling, password storage without Argon2id, scrypt or bcrypt.
- **Data:** personal or sensitive data stored unencrypted, kept too long, logged or sent to third parties; analytics or telemetry without notice.
- **Cryptography:** no home-made crypto; maintained libraries only; no MD5, SHA-1, DES, ECB or static IVs for security purposes; secure randomness; TLS 1.3 with hybrid post-quantum key exchange where the stack supports it; algorithms swappable from one place.
- **Dependencies and supply chain:** vulnerable, outdated, abandoned or pre-release packages in release builds; unpinned versions; local packages without integrity hashes; install scripts; tooling that rewrites code automatically or runs programs found on PATH.
- **Network:** plain HTTP, disabled certificate checks, SSRF, overly permissive CORS.
- **Build and release:** development builds, debug consoles, cheat or test flags, test content, symbols and source maps, verbose errors, logs or metadata (paths, user names, IP addresses) shipped with the build.

## 5. Verify and rate

Check every finding yourself in the code. Drop false positives and list them briefly in the report. Mark confidence: **confirmed** (seen in code or config) or **likely** (depends on something you could not see).

Give each finding exactly ONE severity from this scale, judged in the step 1 context:
- 🔴 **Critical**: exploitable now in the real context with serious harm (compromise of users, money, accounts, data or the machine), or a live secret that is or will become public.
- 🟠 **High**: exploitable under realistic conditions with serious harm, or a known-vulnerable component on a reachable path.
- 🟡 **Medium**: needs unusual conditions or causes limited harm, or a release-hygiene problem with real exposure, such as a development build shipped to players.
- 🔵 **Low**: hardening, minor information leaks, things that only matter if the project changes.
- ⚪ **Info**: no risk now; design choices and notes for the future.

Never use combined labels such as "Low/Medium". When torn between two levels, decide by exploitability in this context and give the reason in one line. IDs follow severity: C1, H1, M1, L1, I1. Sort by severity, then by effort.

## 6. Report

Follow `references/report-template.md` exactly.

- The first screen answers three questions: is it ready, what must be done, and what should the agent do next.
- Every action is concrete, has an effort estimate (S, M or L) and says who can do it: the agent (write its own name, for example Claude), or the user (for example engine upgrades in a GUI, revoking keys, account settings).
- Each finding starts with one plain-language sentence that a non-specialist understands, then the technical detail.
- Mask secrets: first 4 characters and "…". For any exposed secret the action is to revoke and replace it, then remove it from history. Deleting it from the code is not enough.
- Keep "Checked and clean" to a compact table.
- Save the full report as `<project>_security_audit_<YYYY-MM-DD>.md` outside the project folder unless the user wants it elsewhere. In the chat show the verdict, the actions and the next-step question.
- If a previous report for this project is available, fill in "Changes since last audit".

End with the template's next-step question and wait for the answer.

## 7. Fix (only what the user chose)

1. Before changing anything, check for uncommitted work. Recommend a commit or backup first and do it if the user agrees.
2. Apply the chosen actions with minimal changes that keep behaviour. Never weaken a check to make something work. Never invent cryptography.
3. Run the tests or build only if the user agreed. If something cannot be verified, say so.
4. Have the independent reviewer re-check the changed areas.
5. Reply with a short follow-up: done, not done (and why), still open, and the updated verdict.
