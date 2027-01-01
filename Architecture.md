# Architecture

- `mainRun(targetName)` — core loop, tool flow, per-mode logic.
- `ExecuteSequence(targetName)` — wrapper with respawn and position restore.
- `ResolveTargets(arg)` — all / random / nearest / name.
- `RunCommand(mode, arg)` — entry point for chat and GUI.
- `PAGES[1..4]` — mode tables.
- GUI — R-TOOLKIT panel, built with Instance.new and UIListLayout.
