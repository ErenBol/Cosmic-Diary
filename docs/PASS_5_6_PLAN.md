# Pass 5.6 Plan — Pacing, Challenge & Overdrive

## Goals
1. **5-Wave Campaign Overhaul:** Expand all 6 campaign levels (`level_01.tres`–`level_06.tres`) to 5 total waves (~75–100s each) with tightened spawn tempo, mixed multi-archetype formations, and guaranteed power-up drops trimmed to Wave 2, Wave 4, and Elite kills.
2. **Earned Dairy Draft Pacing:** Trigger Dairy Draft only after **Wave 2** on Level 1, and after **Wave 2 & Wave 4** on Levels 2–6 (mid-level spike + pre-finale/pre-boss Synergy checkpoint).
3. **Elite Commanders & Higher Combat Pressure:** Add `is_elite` support on `BaseEnemy` (`1.28×` scale, golden-coral tint, mini HP bar, `2.6×` HP, `0.78×` fire interval, 3-way aimed spreads / dual mines / faster charge, `"ELITE DOWN!"` callout, 4-coin burst + guaranteed power-up) anchoring Wave 5 of non-boss levels, plus stronger baseline enemy/boss HP & bullet speed and twin-shot late-wave turrets.
4. **Hard Mode (`OVERDRIVE`) Toggle:** Persist `hard_mode: bool` in `GameState.settings` (`1.45×` enemy/boss HP, `1.18×` enemy bullet speed, `0.85×` fire interval, meteors active from Level 1 & faster, **`1.5×` Coins & Score**), toggleable via `NORMAL / HARD 1.5x` on `LevelSelect` with a compact `HARD` pill on `HUD`.

## Task Division (Single-Writer Safe)
- **Wave A1 (`[CODEX]` — `docs/handoffs/pass_5_6_a1_pacing_elites_hard.md`):**
  - `resources/wave_data.gd`
  - `resources/levels/level_01.tres`–`level_06.tres`
  - `resources/enemies/*.tres`
  - `autoloads/game_state.gd`, `autoloads/event_bus.gd`
  - `scenes/enemies/base_enemy.gd`, `scenes/enemies/boss_enemy.gd`, `scenes/enemies/wave_spawner.gd`
  - `scenes/hazards/meteor_spawner.gd`, `scenes/pickups/powerup_spawner.gd`, `scenes/pickups/coin_pool.gd`
  - `scenes/main/score_tracker.gd`, `scenes/main/main.gd`
- **Wave B1 (`[AGY]`):**
  - `scenes/ui/level_select.tscn`, `scenes/ui/level_select.gd` (`NORMAL` / `HARD 1.5x` button + hint)
  - `scenes/ui/hud.tscn`, `scenes/ui/hud.gd` (`HARD` badge pill next to Wave counter)
- **Wave C1 (`[AGY]` + `[CODEX]` read-only diff review):**
  - Godot 4.8 headless verification gates (`--import --quit`, `level_select.tscn`, `main.tscn`, `main_menu.tscn`)
  - Read-only Codex diff review + `docs/changelog.md` update.
