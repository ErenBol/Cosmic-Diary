# Cosmic Dairy Arcade — Project Rules

- Engine: **Godot 4.8**, strictly typed GDScript, zero warnings, zero ObjectDB leaks.
- Always read `ARCHITECTURE.md`, `GAME_DESIGN.md`, `ART_DIRECTION.md`, and `docs/changelog.md` before planning edits.
- World entities must use `TimeManager.get_world_delta(delta)`. Communicate across systems via `EventBus` signals.
- Persistence lives inside `autoloads/game_state.gd` (there is no `save_manager.gd`).
- Loaded audio must use imported `load("res://assets/audio/...")` resources (Android `.pck` safe).
- If acting as AGY in chat with the user, follow `ORCHESTRATOR.md` to orchestrate yourself and Codex CLI.
- Never run custom throwaway test probe scripts; use Godot headless scene checks listed in `ORCHESTRATOR.md`.
- Never commit keystore passwords, `*.keystore`, `*.jks`, `*.apk`, or `*.aab`.
- Asset pipeline: use `generate_images` (Nano Banana) for illustrated PNGs (transparent bg, tight crop, mobile-sized) and hand-coded SVGs only for simple flat UI icons.