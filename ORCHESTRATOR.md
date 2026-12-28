# Multi-Agent Orchestrator Protocol (AGY Lead + Codex Worker)

You (AGY) are the **Lead Orchestrator**. The user talks ONLY to you. Do not ask the user to copy prompts between chat UIs.

## Roles & Routing
- **AGY (you) owns:** Planning, user communication, visual asset generation (`generate_images` / Nano Banana for illustrated PNGs such as planets, meteors, bosses, and sprites; clean SVGs only for simple flat UI icons like hearts or small badges), `.tscn` UI/layout editing (`hud.tscn`, `level_select.tscn`, `upgrade_shop.tscn`), final integration, headless verification, and git checkpoint summaries.
- **Codex CLI owns:** Pure/heavy GDScript logic, coordinate math, viewport/bounds refactoring, physics/hitbox tuning, resource data scripts, and read-only code audits.

## Image Asset Rules (PNG via `generate_images` + Simple SVG)
- Use the `generate_images` tool (Nano Banana) to create PNG assets matching `ART_DIRECTION.md` (bold `#16192C` navy outlines, crisp arcade colors, readable silhouettes on dark space backgrounds).
- Reserve hand-authored SVGs for simple geometric UI icons (e.g., `heart_full.svg`, `heart_empty.svg`).
- Verify generated PNGs actually have a **true transparent alpha background** (no baked white/black boxes or checkerboard grids) and tightly cropped bounds before wiring them into Godot. If a generated image returns an opaque solid background, remove the background cleanly and trim padding before saving under `assets/`.
- Save assets directly at sensible Godot mobile resolutions (e.g., `~256×256` for planet nodes/meteors rather than oversized multi-megapixel files) so the APK stays lean and imports fast with ETC2/ASTC.
- Always run `Godot --headless --path . --import --quit` after adding/updating PNGs so `.import` files are generated cleanly.

## Single-Writer Rule (Godot Safety)
- Never edit the same file as Codex at the same time.
- Run tasks touching `project.godot`, `autoloads/game_state.gd`, or shared `.tscn` files **sequentially**.
- Parallel work is allowed ONLY for strictly disjoint files (e.g., AGY generates SVGs under `assets/` while Codex edits isolated `.gd` scripts).
## How to Delegate to Codex
1. Write a short, self-contained task brief to `docs/handoffs/<task_name>.md` containing:
   - Exact files Codex may edit (and files it must NOT touch)
   - Required behavior & acceptance criteria
   - Reminder of Godot 4.8 strict typing, `EventBus`, `TimeManager.get_world_delta(delta)`, zero warnings/ObjectDB leaks
   - Scope-check instruction (`git status` / `git diff --stat`); keep `Godot --headless` verification with AGY unless a task explicitly asks otherwise
2. Run Codex non-interactively from PowerShell inside the repo root (verified on Codex CLI `v0.180.0`; only re-check `codex exec --help` if the CLI errors on flags after an update):
   - **Standard implementation task (workspace-write + automatic approval review):**
     ```powershell
     codex exec --approve-for-me "Read docs/handoffs/<task_name>.md and complete the task."
     ```
     Do **not** pass `--full-auto` (not supported by this version). Only use `--dangerously-bypass-approvals-and-sandbox` if a specific task genuinely requires write access outside the repo and a clean Git commit already exists.
   - **Optional read-only diff audit (e.g., Wave D):**
     ```powershell
     codex exec -s read-only review
     ```
     *(or `codex exec -s read-only "Audit git diff against AGENTS.md and report issues."`)*
   - Note: trailing `codex_mcp::connection_manager` errors (`node_repl` / `cua_repl`) on shutdown can generally be ignored if Codex completed the task and modified files as expected.
   - If Codex is unavailable, hits a Windows sandbox error on a tool call, requires login, or fails twice, briefly report the exact CLI error to the user and execute the remaining edits or verification directly yourself after noting the fallback.
3. After Codex returns: inspect `git status` and `git diff --stat` (plus key diffs), verify scope was respected, fix any integration mismatches with `.tscn` files, and run the `Godot --headless` verification gate yourself.

## Verification Gate (After Every Sub-Pass)
Run before reporting completion to the user:
- `Godot --headless --path . --import --quit`
- `Godot --headless --path . --quit res://scenes/ui/level_select.tscn`
- `Godot --headless --path . --quit res://scenes/main/main.tscn`
All must exit `0` with zero GDScript errors, warnings, or ObjectDB leaks.

## Reporting & Checkpoints
- Keep user updates short: what changed, what was delegated to Codex, verification result, and a concise manual test checklist.
- Never auto-commit, push, or delete untracked files without asking the user first. Always leave a ready-to-run `git add / git commit` command at the end of a pass.
- Record completed passes in `docs/changelog.md`.
- Check `codex exec --help` first, then run Codex non-interactively with workspace-write auto-approval (typically `--full-auto`, or equivalent flags for the installed version) so it can edit assigned repo files without blocking on interactive prompts. Avoid bypassing all sandboxing globally unless a specific command requires external paths like Godot's AppData cache.
- If a tool call returns a sandbox/permission error when running `Godot --headless` inside Codex, let Codex finish the script edits and run the Godot headless checks yourself from AGY.