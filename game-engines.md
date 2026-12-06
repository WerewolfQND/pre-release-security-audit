# Game projects (Unity, Unreal, Godot and others)

## Severity in games

- **Offline single-player:** cheats, god mode and editable saves are design choices (Info), not vulnerabilities.
- **Online features** (leaderboards, multiplayer, purchases, cloud saves, user content): the client is untrusted, and validation must happen on the server.
- **Harm to the player's machine** (code execution through saves, mods or downloaded content) always matters, online or not.

## All engines

- **Release configuration:**
  - the shipped build uses the release configuration (Unity non-Development, Unreal Shipping, Godot release export), not a development one;
  - the release path really exists in the build scripts.
- **Debug features in the build:** consoles, cheat menus, debug overlays, command-line flags (god mode, test modes), test scenes and levels, profiler or remote connection listeners.
- **Build output:**
  - symbols (`.pdb`), logs, build metadata (absolute paths, user names, IP addresses, `git status`);
  - "do not ship" folders packed into the distributed archive.
- **Save and settings files:** unsafe deserialization, file paths built from data, clamping of loaded values. Add integrity protection only if saves affect anything online.
- **Mods and user content:** what gets loaded, from where, and whether it can execute code.
- **Networking, if any:** server-authoritative logic, validation of RPCs and messages, certificate checks for HTTP.
- **Engine version:** check the vendor's security advisories (Unity Security Advisories, Epic/Unreal advisories, Godot releases) for the exact version. Fixing it means upgrading and rebuilding.
- **Editor-side tooling** (risk to the developer's machine):
  - AI assistants and MCP servers inside the editor;
  - scripts that run automatically on editor load;
  - tools that patch code or call programs found on PATH;
  - packages from unofficial registries or local archives without hashes.
- **Repository:** builds, archives or large binaries committed to git history.

## Unity

- `BuildOptions.Development`, `Debug.isDebugBuild`, `DEVELOPMENT_BUILD` guards; Player Connection / autoconnect profiler.
- `BinaryFormatter`, `NetDataContractSerializer`, Newtonsoft `TypeNameHandling` other than `None`; PlayerPrefs used for anything sensitive.
- `UnityWebRequest` with a `certificateHandler` that accepts everything; `insecureHttpOption`.
- `[InitializeOnLoad]` editor scripts with side effects; scoped registries and `file:` packages in `Packages/manifest.json`; preview and experimental packages in release builds (check the Build Report).
- Scenes listed in `EditorBuildSettings` and build scripts; analytics settings (`submitAnalytics`).
- Mono vs IL2CPP is hardening against modding, not a security fix; rate it Info unless the context needs it.

## Unreal

- Packaging configuration (`-clientconfig=Shipping`, `ForDistribution`) in scripts and `DefaultGame.ini`.
- Code guarded by `#if !UE_BUILD_SHIPPING` compiles into Development builds; check what that exposes. Also check `UFUNCTION(Exec)`, CheatManager and console commands that write files.
- Pak signing and encryption: optional for offline games; keys never in a public repository.
- Tokens and keys in `Config/*.ini`.
- Editor plugins: `TargetAllowList` so editor-only code stays out of the game.
- Blueprints, `.uasset` and `.umap` files are binary: say in Limits that Blueprint logic was not reviewed, unless an export is available.

## Godot

- Export presets (debug vs release); loading scripts or resources from `user://` or downloaded files; `.pck` encryption if relevant.
