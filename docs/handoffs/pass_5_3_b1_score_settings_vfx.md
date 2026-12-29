# Handoff: Pass 5.3 Wave B — Score/Combo Tracker, 3-Star & Settings Persistence, Haptics & Floating Callouts

## Role & Rules
- Follow `AGENTS.md`, `ARCHITECTURE.md`, `GAME_DESIGN.md`, and `ART_DIRECTION.md`.
- Engine: **Godot 4.8**, strictly typed GDScript, zero warnings, zero ObjectDB leaks.
- World entities (`FloatingText`) must use `TimeManager.get_world_delta(delta)`.
- Cross-system communication goes through `EventBus` signals.
- Persistence lives in `autoloads/game_state.gd`.
- Do NOT modify `scenes/ui/*`, `assets/`, `project.godot`, `resources/*`, or `docs/changelog.md`.
- Do NOT run `git commit`, `git push`, or `Godot --headless` (AGY runs all Godot verification gates).

## Allowed Files to Create / Edit (ONLY these files)
1. `[MODIFY]` `autoloads/event_bus.gd`
2. `[MODIFY]` `autoloads/game_state.gd`
3. `[MODIFY]` `autoloads/audio_manager.gd`
4. `[NEW]` `scenes/main/score_tracker.gd`
5. `[NEW]` `scenes/vfx/floating_text.gd`
6. `[MODIFY]` `scenes/vfx/vfx_manager.gd`
7. `[MODIFY]` `scenes/player/player.gd`
8. `[MODIFY]` `scenes/main/main.tscn` (explicitly authorized: add pausable `ScoreTracker` child node; AGY is not editing `main.tscn`)
9. `[MODIFY]` `scenes/main/main.gd`

## Requirements

### 1. EventBus Signals (`autoloads/event_bus.gd`)
Add with `@warning_ignore("unused_signal")`:
- `signal score_changed(score: int, combo: int, multiplier: int)`
- `signal callout_requested(world_position: Vector2, text: String, color: Color)`
- `signal run_summary_ready(summary: Dictionary)`

### 2. Persistence for Stars, Best Scores & Settings (`autoloads/game_state.gd`)
- Add persisted state dictionaries:
  - `var level_stars: Dictionary = {}` (string key `str(level_index)` -> `int` `1..3`)
  - `var level_best_scores: Dictionary = {}` (string key `str(level_index)` -> `int >= 0`)
  - `var settings: Dictionary = {}` with default constants:
    - `DEFAULT_BGM_VOLUME: float = 0.85`
    - `DEFAULT_SFX_VOLUME: float = 0.90`
    - `DEFAULT_HAPTICS_ENABLED: bool = true`
    - `DEFAULT_DRAG_SENSITIVITY: float = 1.0`
    - `MIN_DRAG_SENSITIVITY: float = 0.65`
    - `MAX_DRAG_SENSITIVITY: float = 1.65`
- Add clean typed helpers:
  - `get_level_stars(index: int) -> int`
  - `get_total_stars() -> int`
  - `get_max_total_stars() -> int` (`LEVELS.size() * 3`)
  - `get_level_best_score(index: int) -> int`
  - `record_level_result(level_index: int, score: int, stars: int, won: bool) -> Dictionary`
    - Updates `level_best_scores[key]` if `score > previous_best`.
    - Updates `level_stars[key]` if `won` and `stars > previous_stars` (clamped `1..3`).
    - Persists via `save_game()`.
    - Returns `{"best_score": best_score, "is_new_best": is_new_best, "best_stars": best_stars}`.
  - Settings getters & setters:
    - `get_bgm_volume() -> float`
    - `get_sfx_volume() -> float`
    - `is_haptics_enabled() -> bool`
    - `get_drag_sensitivity() -> float`
    - `has_seen_tutorial() -> bool`
    - `set_bgm_volume(value: float) -> void` (clamps `0.0..1.0`, stores in `settings["bgm_volume"]`, calls `AudioManager.apply_volume_settings()`)
    - `set_sfx_volume(value: float) -> void` (clamps `0.0..1.0`, stores in `settings["sfx_volume"]`, calls `AudioManager.apply_volume_settings()`)
    - `set_haptics_enabled(enabled: bool) -> void`
    - `set_drag_sensitivity(value: float) -> void` (clamps `MIN_DRAG_SENSITIVITY..MAX_DRAG_SENSITIVITY`)
    - `mark_tutorial_seen() -> void` (sets `settings["tutorial_seen"] = true` and saves via `save_game()`)
    - `save_settings() -> Error` (returns `save_game()`)
- Persistence rules:
  - Include `"level_stars"`, `"level_best_scores"`, and `"settings"` in `_write_save(...)`.
  - `load_game()` MUST be 100% backward-compatible with old saves missing these keys. If an old save has entries in `completed_levels` without `level_stars`, default each completed level's star count to `1`.
  - Validate loaded types safely; clamp numeric values cleanly.
  - `reset_save()` (`F9`) clears `level_stars` and `level_best_scores` alongside coins/upgrades/spells/completed_levels, while preserving user `settings` (`bgm_volume`, `sfx_volume`, `haptics_enabled`, `drag_sensitivity`) and resetting `tutorial_seen` to `false`.

### 3. Audio Volume Settings (`autoloads/audio_manager.gd`)
- Add `func apply_volume_settings() -> void`:
  - Reads `GameState.get_bgm_volume()` (guarding `_bgm_player != null`): sets `_bgm_player.volume_db = linear_to_db(bgm_vol)` when `bgm_vol > 0.001` else `-80.0`.
- Call `apply_volume_settings()` in `_ready()`.
- In `play_sfx(key: String, pitch_jitter: float = 0.08, volume_db: float = 0.0)`:
  - Read `var sfx_vol: float = GameState.get_sfx_volume()`. If `sfx_vol <= 0.001`, return immediately.
  - Set `player.volume_db = volume_db + linear_to_db(sfx_vol)`.
- Keep existing headless guard and `toggle_mute()` working cleanly on top.

### 4. Score & Combo Tracker (`scenes/main/score_tracker.gd`)
- `class_name ScoreTracker extends Node`
- Constants:
  - `COMBO_WINDOW_SECONDS: float = 3.5`
  - `BOSS_BASE_SCORE: int = 1500`
  - `CARRIER_BOSS_BASE_SCORE: int = 2500`
  - `METEOR_BASE_SCORE: int = 75`
  - `MINE_BASE_SCORE: int = 75`
  - `SCORE_PER_BONUS_COIN: int = 500`
  - `MAX_SCORE_BONUS_COINS: int = 25`
- Tracks `_score: int`, `_combo: int`, `_max_combo: int`, `_multiplier: int = 1`, `_combo_timer: float = 0.0`, `_coins_start: int = 0`, `_damage_taken: int = 0`, `_finalized: bool = false`.
- In `_ready()`: record `_coins_start = GameState.coins`, connect `EventBus.enemy_killed`, `EventBus.boss_defeated`, `EventBus.meteor_destroyed`, `EventBus.mine_popped`, `EventBus.player_hit`, and emit initial `EventBus.score_changed.emit(0, 0, 1)`.
- In `_process(delta: float)`: if `_combo > 0`, decrement `_combo_timer -= delta`; on expiry reset `_combo = 0`, `_multiplier = 1`, emit `EventBus.score_changed.emit(_score, _combo, _multiplier)`.
- Kill scoring:
  - Regular enemy (`enemy_killed` when `enemy_data is not BossData`): `base = maxi(enemy_data.coin_value, 1) * 100`.
  - Boss (`enemy_killed` when `enemy_data is BossData`): `CARRIER_BOSS_BASE_SCORE` if `(enemy_data as BossData).boss_archetype == BossData.BossArchetype.CARRIER` else `BOSS_BASE_SCORE`.
  - Meteor (`meteor_destroyed`): `METEOR_BASE_SCORE` (note: do not award score if meteor shattered on player contact? Wait: simple & safe — award `METEOR_BASE_SCORE` cleanly, or only when `player_hit` didn't occur on same frame!).
  - Mine (`mine_popped`): `MINE_BASE_SCORE`.
  - Increment `_combo += 1`, `_max_combo = maxi(_max_combo, _combo)`, `_combo_timer = COMBO_WINDOW_SECONDS`.
  - Compute `_multiplier`: `1` (`0..2`), `2` (`3..5`), `3` (`6..9`), `4` (`10..14`), `5` (`15+`).
  - Add `base * _multiplier` to `_score`, emit `EventBus.score_changed.emit(_score, _combo, _multiplier)`.
  - If `_multiplier` stepped UP to `2..5`, emit `EventBus.callout_requested.emit(world_position + Vector2(0.0, -28.0), "COMBO x%d!" % _multiplier, Color("#FFD166"))`!
- On `EventBus.player_hit`: `_damage_taken += 1`, reset `_combo = 0`, `_multiplier = 1`, `_combo_timer = 0.0`, emit `EventBus.score_changed.emit(_score, _combo, _multiplier)`.
- `func finalize_run(level_index: int, level_number: int, won: bool, current_hp: int, max_hp: int) -> Dictionary`:
  - Guard `if _finalized: return {}`; set `_finalized = true`.
  - Compute `stars`:
    - If `won`: `stars = 1`, `+1` if `max_hp > 0 and float(current_hp) / float(max_hp) >= 0.70`, `+1` if `_damage_taken == 0 or _max_combo >= 8`.
    - Else: `stars = 0`.
  - Compute `score_bonus_coins: int = mini(int(_score / SCORE_PER_BONUS_COIN), MAX_SCORE_BONUS_COINS) if won else 0`.
  - If `score_bonus_coins > 0`: `GameState.add_coins(score_bonus_coins)`.
  - Call `var record: Dictionary = GameState.record_level_result(level_index, _score, stars, won)`.
  - Build `summary: Dictionary`:
    ```gdscript
    var summary: Dictionary = {
        "won": won,
        "level_number": level_number,
        "score": _score,
        "best_score": int(record.get("best_score", _score)),
        "is_new_best": bool(record.get("is_new_best", false)),
        "max_combo": _max_combo,
        "coins_earned": maxi(GameState.coins - _coins_start, 0),
        "score_bonus_coins": score_bonus_coins,
        "stars": stars,
        "damage_taken": _damage_taken,
    }
    ```
  - Emit `EventBus.run_summary_ready.emit(summary)` and return `summary`.

### 5. Floating Callouts & Haptics (`scenes/vfx/floating_text.gd`, `scenes/vfx/vfx_manager.gd`)
- `scenes/vfx/floating_text.gd` (`class_name FloatingText extends Node2D`):
  - Creates a centered child `Label` (`font_size = 18`, dark navy outline `#16192C` size `4`, `mouse_filter = Control.MOUSE_FILTER_IGNORE`, `z_index = 8`).
  - `func setup(text: String, tint: Color) -> void` sets text & font color.
  - In `_process(delta: float)`: advances `_elapsed += TimeManager.get_world_delta(delta)` (or raw `delta` when paused? Actually `FloatingText` is added under `VfxManager` which has `process_mode = 3`; check `if get_tree().paused: return` and use `delta` so callouts pause cleanly on pause and remain crisp during Time Slow!), rises upward `-46.0 * delta`, fades alpha smoothly over `0.75s`, then `queue_free()`.
- `scenes/vfx/vfx_manager.gd`:
  - Preload `FloatingText` script (`const FLOATING_TEXT_SCRIPT = preload("res://scenes/vfx/floating_text.gd")`).
  - Connect `EventBus.callout_requested` -> spawn `FloatingText` at `world_position` and call `setup(text, color)`.
  - Add `_vibrate(duration_ms: int) -> void`:
    - Only runs if `GameState.is_haptics_enabled()`, `DisplayServer.get_name() != "headless"`, and `(OS.get_name() == "Android" or OS.get_name() == "iOS")`.
    - Calls `Input.vibrate_handheld(duration_ms)`.
  - Trigger `_vibrate`: `45` on `_on_player_hit`, `30` on `emp_zap`, `65` on `_on_nova_bomb_detonated`, `110` on `_on_boss_defeated`.
  - Also spawn a `"+12 COINS!"` gold callout on `_on_boss_defeated`.

### 6. Player Drag Sensitivity & Pickup Callouts (`scenes/player/player.gd`)
- In `_unhandled_input`, scale relative drag by `GameState.get_drag_sensitivity()`:
  `_move_to(position + drag.relative * GameState.get_drag_sensitivity())`.
- In `_apply_powerup(data: PickupData)`, emit `EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), ...)` for:
  - Heal: `"+1 HP"`, `Color("#4ADE80")`
  - Shield: `"SHIELD!"`, `Color("#4ADE80")`
  - Repeat weapon crate: `"+5 COINS"`, `Color("#FFD166")`
  - Spell pickup:
    - If added: `"NOVA +1"` / `"EMP +1"` / `"WINGMAN +1"` (derive short label cleanly from `data.spell_id`, color from `spell_data.accent_color` or `data.color`)
    - If full: `"+10 COINS"`, `Color("#FFD166")`

### 7. Wire `ScoreTracker` in `scenes/main/main.tscn` and `scenes/main/main.gd`
- In `scenes/main/main.tscn`:
  - Add `[ext_resource type="Script" path="res://scenes/main/score_tracker.gd" ...]` (update `load_steps` accurately!).
  - Add `[node name="ScoreTracker" type="Node" parent="."]` with `process_mode = 1` and the `score_tracker.gd` script.
- In `scenes/main/main.gd`:
  - Add `@onready var _score_tracker: ScoreTracker = $ScoreTracker`.
  - In `_finish_run()` (when `not _won`): call `_score_tracker.finalize_run(_level_number - 1, _level_number, false, _player.current_hp, _player.max_hp)`.
  - In `_on_level_completed(completed_level: int)`: right before `_finish_run()` / `EventBus.level_clear_sequence_finished.emit(completed_level)`, call `_score_tracker.finalize_run(_level_number - 1, _level_number, true, _player.current_hp, _player.max_hp)`.
  - (Note: ensure `finalize_run` runs cleanly even if `_on_level_completed` has already called `GameState.advance_level()` via `GameState._on_level_completed` — using `_level_number - 1` guarantees the completed level's index is recorded accurately!)

## Acceptance Criteria & Reporting
- All GDScript strictly typed, zero warnings, zero ObjectDB leaks, backward-compatible save loading.
- Run `git status -s` and `git diff --stat` and confirm ONLY the authorized files above were created/modified.
