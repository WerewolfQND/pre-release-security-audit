# Pre-release Security Audit — a Claude skill

An on-demand skill that makes Claude run a **full security audit of a whole project before release** and fix the unsafe parts.

It never runs by itself. Nothing happens and no tokens are spent until you explicitly ask for it, which makes it a lightweight alternative to always-on security hooks during development.

## What it does

1. **Refreshes current guidance first.** Before every audit Claude searches for the newest OWASP Top 10 lists, recent security advisories for your stack (including post-quantum cryptography guidance), and known CVEs for the exact dependency versions you use. If anything newer contradicts the built-in checklist, the newer guidance wins and the report says so.
2. **Inventories the project:** languages, frameworks, entry points, data storage, network traffic, dependencies.
3. **Runs an independent audit.** A separate subagent that did not write the code reviews the whole project against the checklist, so the work is not grading itself.
4. **Verifies every finding** against the code and drops false positives.
5. **Fixes** critical and high issues with minimal, behaviour-preserving changes. Medium and low issues, or anything that changes features or architecture, are listed for your decision first.
6. **Re-checks** the fixed areas and writes a short report in your language: verdict, what was fixed, what needs your decision, what was checked and clean, sources used, and the limits of the audit.

### Checklist areas

Injection · XSS and unsafe HTML · hardcoded secrets · authentication and access control · personal data handling · cryptography (no home-made crypto, modern algorithms, hybrid post-quantum TLS where supported, crypto agility) · dependencies · network security · game/client-side cheating vectors · leftover debug and test code in builds.

## Installation

### Claude apps (claude.ai, desktop, mobile)

1. Download this repository (**Code → Download ZIP**) and unzip it.
2. Zip the `pre-release-security-audit` folder on its own, so the archive contains that folder with `SKILL.md` inside.
3. Upload the ZIP in the skills section of Claude's settings. Skill support depends on your plan and, for team plans, your organization's settings.

### Claude Code

Copy the `pre-release-security-audit` folder into your skills directory:

```bash
# for all your projects
cp -r pre-release-security-audit ~/.claude/skills/

# or only for one project
cp -r pre-release-security-audit <your-project>/.claude/skills/
```

Start a new session and the skill is available.

## Usage

When your project is ready for release, ask Claude in any language, for example:

> Run a pre-release security audit of this project.

> Do a full security check before release and fix what's unsafe.

### Works best with

- **Web search**, for the up-to-date guidance step. Without it, the audit falls back to the built-in checklist and says so in the report.
- **Subagents** (Claude Code and Claude apps that support them), for the independent audit. Without them, Claude does a separate clean pass and notes that it was not independent.
- **Access to the whole project** and, ideally, the ability to run it or its tests after fixes.

## Disclaimer

This skill is a best-effort assistant, **not a guarantee of security** and not a replacement for a professional security review, penetration testing, or dedicated scanning tools. AI reviewers can miss vulnerabilities and report false positives. For anything that handles payments, user accounts, or other people's personal data, get a human security review before release.

Provided "as is", without warranty of any kind. See [LICENSE](LICENSE).

## Contributing

Issues and pull requests are welcome, especially:
- checklist items for stacks not covered yet;
- examples of false positives or missed issues;
- improvements to the report format.

## License

[MIT](LICENSE)
