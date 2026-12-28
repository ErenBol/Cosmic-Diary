# Cosmic Dairy Arcade — Codex Worker Rules

## Engine & Architecture
- **Engine:** Godot 4.8, strictly typed GDScript, zero warnings, zero ObjectDB leaks.
- Before editing, read the relevant parts of `ARCHITECTURE.md`, `GAME_DESIGN.md`, `ART_DIRECTION.md`, and `docs/changelog.md`.
- World entities must use `TimeManager.get_world_delta(delta)` for time-scaling and pause safety.
- Cross-system communication goes through `EventBus` signals.
- Persistence lives in `autoloads/game_state.gd` (there is no `save_manager.gd`).
- Audio must use imported `load("res://assets/audio/...")` resources (Android `.pck` safe).

## Role Boundaries (Single-Writer Rule)
- You are executing delegated **worker tasks** specified in `docs/handoffs/<task_name>.md` by the Lead Orchestrator (AGY).
- Edit **only** the files explicitly listed in the assigned handoff file.
- Do not modify `.tscn` UI layouts, `assets/` images/SVGs/WAVs, or `docs/changelog.md` unless the handoff explicitly authorizes it.
- Do not generate placeholder art or run throwaway probe scripts.
- Do not run `git commit`, `git push`, or delete untracked files.
- Never commit keystore passwords, `*.keystore`, `*.jks`, `*.apk`, or `*.aab`.

## Verification
- After edits, run any verification commands listed in the handoff (typically Godot 4.8 headless import/scene checks) and report exact exit codes, errors, warnings, and modified files.