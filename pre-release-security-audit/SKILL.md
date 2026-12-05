---
name: pre-release-security-audit
description: Full security audit of a whole project before release, then fixing unsafe code. Use ONLY when the user explicitly asks for a pre-release or full security check of a project.
---

# Pre-release security audit

Run this only on explicit request, in any language (e.g. "run a pre-release security audit", "do a full security check of the project", "check the project before release"). Never start it on your own during normal development.

## 0. Scope
- Audit the WHOLE project, not just recent changes: every source file, config, build script, dependency manifest, and bundled assets that contain code.
- Ask once (only if unclear): what the project is, where it will run (browser / desktop / server / mobile), whether it handles accounts, payments, personal data, or network traffic.
- Create a task list: current guidance → inventory → independent audit → verify findings → fix → re-check → report.

## 0.5 Current guidance (always, before auditing)
The checklist below is a snapshot and your own knowledge has a cutoff, so refresh it on every run:
- Note today's date. Search the web for the latest OWASP Top 10 lists relevant to the project (Web, API, LLM, Mobile) and use the newest edition.
- Search for recent security advisories from the last 12 months that affect the project's stack: language/runtime, frameworks, browsers or platforms, and cryptography (e.g. NSA/CISA/NIST/BSI post-quantum guidance, deprecated algorithms or key sizes).
- After the inventory (step 1), look up known vulnerabilities (CVEs/GHSA) for the exact dependency versions in use, in addition to running the ecosystem's audit tool.
- If current guidance contradicts this checklist (a recommendation changed, an algorithm is now discouraged, a newer standard exists), follow the current guidance and mention the difference in the report.
- Pass the relevant current findings to the independent audit agent together with the checklist.
- Prefer primary sources (standards bodies, vendors, official advisories) over blogs. If web search is unavailable, say so in the report and treat the audit as based on the snapshot checklist only.

## 1. Inventory
List languages, frameworks, entry points, external services, where data is stored, what crosses the network, and every third-party dependency with its version.

## 2. Independent audit
The audit is done by a separate agent that did not write the code (spawn a fresh general-purpose subagent with only the project path, this checklist and the step 0.5 findings), so the work is not grading itself. If the environment cannot spawn subagents, do the audit as a separate, clean pass over the code and state in the report that it was not independent. Ask for findings with file, line, severity (critical / high / medium / low), a concrete exploit scenario, and a proposed fix.

Checklist:
- **Injection**: SQL/NoSQL, shell/subprocess, eval / new Function, template injection, path traversal, unsafe deserialization (pickle, yaml.load, etc.).
- **Web/HTML**: XSS (innerHTML, document.write, unsanitized user or remote content), unsafe postMessage, open redirects, missing Content-Security-Policy where applicable, scripts loaded from untrusted CDNs without integrity hashes.
- **Secrets**: API keys, tokens, passwords, private keys in code, configs, comments, git history, or shipped bundles.
- **Auth & access**: missing or client-side-only checks, IDOR, weak session handling, password storage not using a modern KDF (Argon2id / scrypt / bcrypt).
- **Data**: personal or sensitive data stored unencrypted, kept longer than needed, logged, or sent to third parties; browser storage (localStorage etc.) used for secrets.
- **Cryptography**: no home-made crypto; only well-maintained libraries; no MD5/SHA-1/DES/ECB/static IVs; secure randomness; TLS 1.3 with hybrid post-quantum key exchange (e.g. X25519MLKEM768) where the stack supports it; algorithms behind a single configurable point so they can be swapped quickly (crypto agility).
- **Dependencies**: outdated or vulnerable packages (run the ecosystem's audit tool when available: npm audit, pip-audit, etc.), abandoned packages, unpinned versions, suspicious install scripts.
- **Network**: plain HTTP, disabled certificate verification, SSRF from user-controlled URLs, overly permissive CORS.
- **Game/client specifics**: client-trusted scores, currency or unlock state that should be validated server-side (if a server exists); save files that execute or deserialize code.
- **Build & release**: debug flags, source maps, test accounts or backdoors left in, verbose error messages exposing internals.

## 3. Verify
Before fixing, check each finding yourself against the code. Drop false positives and say why. Keep severity honest; do not inflate.

## 4. Fix
- Fix critical and high findings directly with minimal, targeted changes that keep behaviour the same.
- For medium/low findings, or any fix that changes features, architecture, or user-visible behaviour, list them and ask the user before changing.
- Never weaken a check to make something work. Never invent cryptography.
- After fixing, run the project or its tests if possible, then have the independent agent re-check only the fixed areas.

## 5. Report (in the user's language)
Short, scannable:
1. Verdict: ready to release / ready after listed items / not ready.
2. Fixed: each item with file, what was wrong, what changed.
3. Needs your decision: remaining items with severity and recommended action.
4. Checked and clean: the checklist areas with no findings.
5. Sources: the guidance and advisories checked in step 0.5, with dates, and any place where current guidance overrode this checklist.
6. Limits: what the audit could not cover (e.g. no server code available, no runtime testing, no independent subagent, no professional pen-test). For anything handling payments, accounts, or other people's personal data, recommend a human security review before release.
