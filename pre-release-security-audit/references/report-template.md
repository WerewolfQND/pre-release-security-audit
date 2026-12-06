# Report template

Translate headings and fixed phrases into the report language. Keep the order. Leave out a section only where the template says it is optional.

```markdown
# Security audit: <project> · <YYYY-MM-DD>

**Verdict:** 🔴 Not ready · 🟡 Ready after the required actions · 🟢 Ready   ← keep one
<one sentence: why>

**Context:** <what it is, where it runs, what is exposed> (confirmed | assumed)
**Scope:** <quick | standard | deep>, <what was audited>, read-only, nothing changed

| 🔴 Critical | 🟠 High | 🟡 Medium | 🔵 Low | ⚪ Info |
|:-:|:-:|:-:|:-:|:-:|
| n | n | n | n | n |

## Actions

### Required before release
| # | Action | Fixes | Effort | Who |
|---|---|---|---|---|
| 1 | <imperative and concrete> | C1 | S | <agent name> |

### Recommended
<same table, numbering continues>

### Optional
<same table, numbering continues>

### Your decisions
| # | Question | Options | Recommendation |
|---|---|---|---|
| D1 | <question> | A: … · B: … | A, because … |

## Next step
**Which actions should I do now?** Reply with numbers (for example `1, 3`), `all required`, `all` or `none`, and answer the decisions (D1, …) in the same message.

## Findings

### 🔴 C1 · <short title>
**In plain words:** <one sentence a non-specialist understands>
- **Where:** `path:line`
- **Risk:** <realistic attack scenario in this context>
- **Fix:** <what to change>
- **Confidence:** confirmed | likely (<what could not be checked>)

<Critical first, then High, Medium, Low. Info items: one line each.>

## Changes since last audit   ← optional, only with a previous report
- **New:** …
- **Fixed:** …
- **Still open:** …

## Checked and clean
| Area | Result |
|---|---|
| Secrets (code and git history) | ✅ none found |

## Not applicable
- <area>: <why, one line>

## Dismissed findings
- <finding>: <why it is a false positive, one line>

## Sources (checked <YYYY-MM-DD>)
- <source>: <what it was used for>
- <any difference between current guidance and the skill's checklist>

## Limits
- <what was not checked and why>
```

## Rules for the verdict

- 🔴 **Not ready**: at least one Critical finding is open.
- 🟡 **Ready after the required actions**: no Critical, but High findings or Required actions are open.
- 🟢 **Ready**: only Medium, Low or Info items remain and none of them is Required.

## Rules for actions

- **Required**: every Critical and High finding, and Medium findings that ship something to players or users (for example a development build).
- **Recommended**: other Medium and Low findings worth doing before this release.
- **Optional**: Low and Info items, and hardening for the future.
- One action may fix several findings; list all their IDs in "Fixes".
- "Who" is the agent (use its own name, for example Claude) when the change can be made in the project files. It is the user when it needs a GUI, an account, a purchase, a key rotation or a decision only they can make.
