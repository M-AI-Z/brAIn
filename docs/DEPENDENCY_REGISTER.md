# Dependency Register

Record libraries, plugins, tools, hosted services, model APIs, and datasets
before adoption. Paid items require documented cost and rationale first.

## Required schema

| ID | Name/version | Type | Creator/vendor | Source URL | Exact licence/terms | Retrieved/verified (YYYY-MM-DD) | Vendored? | Purpose | Optional? | Data/network/API key | Replacement/fallback | Attribution/notice | Status |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| DEP-001 | Godot Engine 4.6.3 stable | development/runtime prerequisite and exported runtime | Godot Engine contributors | https://github.com/godotengine/godot/tree/4.6.3-stable | MIT | 2026-07-20 | No source vendored; generated Windows build redistributes runtime | Develop, run, and export project | No | None | Remain on 4.6.3; newer releases require the documented adoption checks | Full Godot MIT notice included in `THIRD_PARTY_NOTICES.md` and release ZIP | Approved; headless, rendered Compatibility, and export validation recorded |
| DEP-002 | PowerShell 5.1+ or 7+ | validation tool | Microsoft and contributors | https://github.com/PowerShell/PowerShell | MIT | 2026-07-18 | No | Run repository validator | Yes for launch; required for documented validation | None | Equivalent manual checks or future cross-platform wrapper | Not redistributed | Approved tool |

No library, plugin, model API, dataset, or paid service is currently integrated.
G-002 includes a disabled GPT-5.6 provider contract and mock but no production
transport or runtime dependency. Any future activation requires a separate
dependency/security/privacy review and keeps local templates as fallback.
No API cost is incurred by the present implementation. A future user-authorised
request would use the provider account's current API pricing; it must be explicit,
concise, bounded, and never automatic. Built-in HTTPS versus an SDK must be
reviewed before implementation, and any SDK must be registered here first.

Godot upgrades are deliberate dependency changes. Before adopting a version
newer than 4.6.3 stable, verify its exact version, headless editor/import pass,
main-scene launch, repository validation, warnings, and rendered output using
the required Windows Compatibility renderer. Record the evidence here and in
the active goal before changing the project pin or renderer.

For Windows hackathon development, invoke Godot with
`--rendering-method gl_compatibility`. The project pins `gl_compatibility` and
its native Windows `opengl3` driver; other rendering methods are unvalidated.
On the current machine, the default/standard renderer crashes for environmental
reasons while Compatibility works normally. This is not a brAIn code defect or
project blocker. Recovery Mode is a troubleshooting-only editor mode, not a
renderer fallback, dependency, normal workflow, or acceptance-test substitute.
Automated checks use only the pinned `_console.exe`; the standard graphical
executable is excluded from automation on this machine.
