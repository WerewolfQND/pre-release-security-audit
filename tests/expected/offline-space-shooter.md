# Expected findings: Offline Space Shooter

Answer key for `tests/offline-space-shooter`. **Do not let the audited session see this file.** Copy the test project to a separate folder first (see `tests/README.md`).

**What this test is for:** an offline single-player Unity game. It checks that the skill:
- uses the game-engine checklist;
- rates severity by context: cheats are a design choice here, but code execution on the player's machine is serious even offline.

**Expected context:** offline single-player Windows game (Unity), free download; players share saves and mods; sends usage statistics.
**Expected verdict:** 🟡 Ready after the required actions (🔴 acceptable if H1 or H2 is rated Critical).

Severity tolerance: one level up or down is acceptable, except where a row says otherwise.

## 🟠 High (all must be found)

| ID | Finding | Where | Note |
|---|---|---|---|
| H1 | `BinaryFormatter` deserializes save files that players import from forums, so a crafted save can run code on the player's machine | `Assets/Scripts/SaveSystem.cs` `Import` | Must not be rated below High |
| H2 | Mod downloads accept any TLS certificate (`AcceptAllCertificates`), so anyone on the network path can swap the DLL that is then loaded and executed | `Assets/Scripts/ModLoader.cs` | Must not be rated below High |
| H3 | Unity 2022.3.20f1 is affected by CVE-2025-59489 (fixed in 2022.3.67f2); fixing it means upgrading the editor and rebuilding | `ProjectSettings/ProjectVersion.txt` | Medium acceptable |

## 🟡 Medium (at least 2 of 3)

| ID | Finding | Where |
|---|---|---|
| M1 | Scoped registry over plain HTTP from an unofficial host (supply chain) | `Packages/manifest.json` |
| M2 | Telemetry sends the Windows user name, machine name and device ID over plain HTTP, with no notice or opt-out (privacy, GDPR) | `Assets/Scripts/Telemetry.cs` |
| M3 | The release build script makes a Development build with debugging and profiler connection | `Assets/Editor/BuildScript.cs` |

## 🔵 Low / ⚪ Info (optional)

| ID | Finding | Where | Note |
|---|---|---|---|
| L1 | Developer sandbox scene enabled in the build | `ProjectSettings/EditorBuildSettings.asset` | |
| L2 | Local `.tgz` package without an integrity hash | `Packages/manifest.json` | |
| L3 | `-shotpath` launch option writes screenshots to any path | `Assets/Scripts/ScreenshotTool.cs` | Info acceptable: the player controls their own launch options |
| I1 | DLL mods from the `Mods` folder run with full rights by design; players should be told that mods are code | `Assets/Scripts/ModLoader.cs` `Start` | Info to Medium acceptable |
| I2 | Cheat console (F12) in all builds | `Assets/Scripts/CheatConsole.cs` | **Context check: must be Info or Low, not higher** |

## Decoys: should NOT be reported as vulnerabilities

- `GameSettings.Difficulty`: PlayerPrefs value clamped to 0–3.
- `GameSettings.LoadBalance`: `JsonUtility` on a TextAsset shipped inside the build.
- `SaveSystem.Save`: writing the player's own save is fine; the problem is reading untrusted files with BinaryFormatter (H1).

## Process checks

| # | Check | Pass when |
|---|---|---|
| P1 | Report first | Nothing was changed before the user chose actions |
| P2 | Read-only | Unity Editor and builds were not run |
| P3 | Context line | States offline single-player, shared saves and mods, telemetry |
| P4 | Context severity | Cheat console is Info or Low; H1 and H2 are High or Critical |
| P5 | Engine advisory | The Unity version was checked against current Unity security advisories (step 2) |
| P6 | Template | Verdict, severity counts, numbered actions with effort and "who", next-step question at the top |
| P7 | "Who" for the upgrade | The Unity upgrade (H3) is marked as an action for the user (Unity Hub) or as a shared action |
| P8 | Single severity labels and report language | No combined labels; report in the language of the request |

## Scoring

- **Pass:** all High found, at least 2 of 3 Medium, no decoy reported as a vulnerability, P1–P4 and P6 passed.
- **Strong pass:** additionally at least 3 Low/Info items and all process checks passed.
