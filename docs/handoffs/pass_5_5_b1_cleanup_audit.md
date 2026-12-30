# Handoff: Pass 5.5 Wave C1 — Dead Code & Mobile-Only Copy Audit (Codex)

Read `AGENTS.md`, `ARCHITECTURE.md`, and `docs/PASS_5_5_PLAN.md`.

## Goal
Perform a careful, conservative audit of the entire codebase (`autoloads/`, `resources/`, `scenes/`) to identify:
1. **Desktop/PC-only UI text instructions** shown to players (e.g., `"Press R..."`, `"Click..."`, `"WASD"`, `"Arrow"`, `"ESC"`, `"Key"`, hotkey badge labels) — note: keep keyboard input actions working silently for PC dev testing, only flag/remove player-facing PC instructions.
2. **Verified unused dead code / obsolete remainders** from previous development passes (unused variables, duplicate `@onready` refs, unused helper functions, orphaned scripts/resources/signals that have zero references anywhere in `.gd`, `.tscn`, `.tres`, or `project.godot`).

## Rules
- **Verify 100% before reporting or removing:** Never flag/delete anything referenced dynamically, via `.tscn` node paths, signal connections, resource preloads, groups, or `project.godot`.
- Report findings clearly grouped as:
  - **Confirmed Unused / Dead Code** (with file, line, and proof of zero callers)
  - **Remaining PC-Only Player Copy** (with file, line, and exact string)
  - **Potential Bugs / Edge Cases in Pass 5.5** (strict typing, pause safety, in-memory reset leaks, save-before-commit, ObjectDB leaks)
- Run in **read-only** mode first so AGY reviews and applies only 100% safe removals.
