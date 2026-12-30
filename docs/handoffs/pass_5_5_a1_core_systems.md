# Handoff: Pass 5.5 Wave A1 — Addiction Loop Core Systems (Codex)

Read `AGENTS.md`, `ARCHITECTURE.md`, `GAME_DESIGN.md`, `ART_DIRECTION.md`, and `docs/PASS_5_5_PLAN.md` before editing.

## Strict Rules
- **Engine:** Godot 4.8, strictly typed GDScript, zero warnings, zero ObjectDB leaks.
- Use `TimeManager.get_world_delta(delta)` for all world entities; communicate across systems via `EventBus`.
- **Single-Writer Scope:** Edit/create ONLY the files listed below. Do **NOT** touch `.tscn` files, `assets/`, `scenes/ui/`, or `docs/changelog.md` (AGY handles all `.tscn` and UI files in Wave B1).
- Do NOT run `git commit`, `git push`, or throwaway probe scripts.

## Allowed Files
### Create
- `resources/run_mod_data.gd`
- `resources/run_mods/ricochet_milk.tres`
- `resources/run_mods/combo_overclock.tres`
- `resources/run_mods/glass_cannon.tres`
- `resources/run_mods/vampire_cream.tres`
- `resources/run_mods/graze_shield.tres`
- `resources/run_mods/second_wind.tres`
- `resources/run_mods/mine_hijacker.tres`
- `resources/run_mods/spell_recycler.tres`
- `resources/run_mods/lucky_magnet.tres`
- `scenes/main/run_mod_manager.gd`

### Edit
- `autoloads/event_bus.gd`
- `autoloads/game_state.gd`
- `autoloads/audio_manager.gd`
- `scenes/main/score_tracker.gd`
- `scenes/main/main.gd`
- `scenes/main/scrolling_background.gd`
- `scenes/player/player.gd`
- `scenes/projectiles/player_bullet.gd`
- `scenes/projectiles/bullet_pool.gd`
- `scenes/projectiles/enemy_bullet.gd`
- `scenes/projectiles/enemy_bullet_pool.gd`
- `scenes/pickups/coin.gd`
- `scenes/pickups/coin_pool.gd`
- `scenes/pickups/powerup_spawner.gd`
- `scenes/enemies/wave_spawner.gd`
- `scenes/enemies/milk_mine.gd`
- `scenes/hazards/meteor.gd`
- `scenes/hazards/meteor_spawner.gd`
- `scenes/vfx/vfx_manager.gd`

---

## Detailed Requirements

### 1. EventBus (`autoloads/event_bus.gd`)
Add these signals (with `@warning_ignore("unused_signal")`):
- `signal player_grazed(world_position: Vector2, graze_count: int)`
- `signal run_draft_requested(options: Array[RunModData], matching_tag: int)` (`matching_tag = -1` if no first pick yet, else the `int(RunModData.Tag)` of the first pick so UI can mark Synergy matches)
- `signal run_mod_selected(mod_data: RunModData)`
- `signal run_synergy_unlocked(synergy_id: String, title: String, description: String, accent_color: Color)`
- `signal instant_retry_requested()`

### 2. RunModData & 9 `.tres` Resources (`resources/run_mod_data.gd`, `resources/run_mods/*.tres`)
Create `class_name RunModData extends Resource`:
- `enum Tag { STRIKE, GUARD, CHAOS }`
- `@export var id: String = ""`
- `@export var display_name: String = ""`
- `@export var description: String = ""`
- `@export var tag: Tag = Tag.STRIKE`
- `@export var accent_color: Color = Color("#FF5C77")`
- `@export var icon_texture: Texture2D`
- Helper `func get_tag_label() -> String` returning `"STRIKE"`, `"GUARD"`, or `"CHAOS"`.

Create 9 `.tres` files referencing existing icon SVGs under `res://assets/sprites/ui/` or `res://assets/sprites/pickups/` (check exact paths on disk before referencing!):
1. `ricochet_milk.tres` (STRIKE, `#FF5C77`): "Shots bounce once off the top & bottom edges."
2. `combo_overclock.tres` (STRIKE, `#FF5C77`): "At 3x+ combo, +28% fire rate & golden shots."
3. `glass_cannon.tres` (STRIKE, `#FF5C77`): "+40% weapon damage, but hull hits deal 2 dmg."
4. `vampire_cream.tres` (GUARD, `#4ADE80`): "Every 8 kills restores +1 HP (or Shield if full)."
5. `graze_shield.tres` (GUARD, `#4ADE80`): "Every 6 grazes zaps nearby foes & erases close bullets."
6. `second_wind.tres` (GUARD, `#4ADE80`): "Taking hull damage clears nearby bullets + 1.2s invuln."
7. `mine_hijacker.tres` (CHAOS, `#FFD166`): "Popping mines or meteors fires 4 friendly shrapnel shots."
8. `spell_recycler.tres` (CHAOS, `#FFD166`): "40% chance to refund spells (+1 Nova if empty now)."
9. `lucky_magnet.tres` (CHAOS, `#FFD166`): "+70px pickup magnet & every 4th coin pays double."

### 3. RunModManager (`scenes/main/run_mod_manager.gd`)
`class_name RunModManager extends Node`:
- Preloads all 9 `RunModData` `.tres` in `const MOD_POOL: Array[RunModData]`.
- Tracks `active_mods: Array[RunModData] = []`, `active_mod_ids: Dictionary[String, bool] = {}`, `active_synergy_id: String = ""`, `_draft_open: bool = false`.
- Exposes helpers:
  - `has_mod(mod_id: String) -> bool`
  - `has_synergy(synergy_id: String) -> bool`
  - `is_draft_open() -> bool`
  - `get_active_mods() -> Array[RunModData]`
  - `build_draft_options() -> Array[RunModData]`:
    - Picks 3 unique unowned mods.
    - Guarantees they are NEVER all the same tag.
    - If `active_mods.size() == 1`, guarantees at least 1 option shares `active_mods[0].tag` and the other 2 come from the other two tags!
    - Shuffles the 3 options cleanly.
  - `request_draft() -> bool`: generates 3 options, sets `_draft_open = true`, emits `EventBus.run_draft_requested.emit(options, first_tag)`, returns `true`.
  - `select_mod(mod_data: RunModData) -> void`:
    - Ignores if `mod_data == null` or already owned.
    - Adds to `active_mods` / `active_mod_ids`, sets `_draft_open = false`.
    - Emits `EventBus.run_mod_selected.emit(mod_data)`.
    - Checks Synergy: if 2 mods share a tag and `active_synergy_id.is_empty()`:
      - `Tag.STRIKE` -> `active_synergy_id = "super_nova_rounds"`, emit `EventBus.run_synergy_unlocked.emit("super_nova_rounds", "SYNERGY: SUPER NOVA ROUNDS", "Every 5th shot fires a 2.2x piercing mega-bolt!", Color("#FF5C77"))`
      - `Tag.GUARD` -> `active_synergy_id = "fortress_cream"`, emit `EventBus.run_synergy_unlocked.emit("fortress_cream", "SYNERGY: FORTRESS CREAM", "Instant Shield + heals trigger mini Time Slow!", Color("#4ADE80"))`
      - `Tag.CHAOS` -> `active_synergy_id = "jackpot_cascade"`, emit `EventBus.run_synergy_unlocked.emit("jackpot_cascade", "SYNERGY: JACKPOT CASCADE", "20% bonus coin burst on kills + 2x shrapnel!", Color("#FFD166"))`
  - `reset_for_run() -> void`: clears `active_mods`, `active_mod_ids`, `active_synergy_id`, `_draft_open = false`.
- Also handles `jackpot_cascade` bonus coin drops (20% chance on non-boss `EventBus.enemy_killed` to emit 2 `coin_drop_requested` around `world_position`) and `spell_recycler` (on `EventBus.spell_cast`, if `has_mod("spell_recycler")` and `randf() < 0.40`, call `GameState.add_spell_charge(spell_id, 1)` and emit a gold `"REFUND!"` callout at player position). Note: avoid infinite recursion—`add_spell_charge` does not emit `spell_cast`.

### 4. Persistence (`autoloads/game_state.gd`)
- Add `var level_best_progress: Dictionary = {}` (keyed by `str(level_index)`, float `0.0..1.0`).
- Backward-compatible load in `load_game()` (defaults to `{}` for old saves; if level is already in `completed_levels`, default progress is `1.0`; validate float/int `0.0..1.0`).
- Persist `level_best_progress` in `_write_save()` and clear to `{}` in `reset_save()`.
- Add `get_level_best_progress(index: int) -> float`.
- Extend `record_level_result(level_index: int, score: int, stars: int, won: bool, run_progress: float = 0.0) -> Dictionary`:
  - Save-before-commit `next_progress` (if `won`, `1.0`; else `maxi` of previous best and clamped `run_progress`).
  - Return `"previous_best_progress"`, `"best_progress"`, `"is_new_best_progress"` alongside existing keys.

### 5. Audio Combo Pitch & Graze Chime (`autoloads/audio_manager.gd`)
- Track `_current_combo_multiplier: int = 1` via `EventBus.score_changed`.
- Add optional `pitch_override: float = -1.0` parameter to `play_sfx(key: String, pitch_jitter: float = 0.08, volume_db: float = 0.0, pitch_override: float = -1.0)`:
  - When `pitch_override > 0.0`, use `pitch_override + randf_range(-jitter, jitter)` clamped to `[0.5, 2.2]`.
- On `_on_enemy_killed`: pitch `enemy_pop` up cleanly by multiplier (`1.0 + float(clampi(_current_combo_multiplier - 1, 0, 4)) * 0.065`).
- Connect `EventBus.player_grazed`: play crisp high-pitched graze spark using `"ui_click"` (at `pitch_override = 1.48 + float(_current_combo_multiplier - 1) * 0.06`, `pitch_jitter = 0.03`, `volume_db = -4.0`).

### 6. ScoreTracker Run Progress, Graze & Reset (`scenes/main/score_tracker.gd`)
- Track real level progress without faking:
  - Configure with `reset_for_run(level_data: LevelData) -> void` (called from `Main._ready()` and `Main.reset_run_in_memory()`).
  - Track `_total_wave_weight: float` (`waves.size() * 1.0 + (1.5 if has_boss else 0.0)`), `_completed_waves: int`, `_current_wave_enemies: int`, `_current_wave_kills: int`, `_boss_spawned: bool`, `_boss_hp_ratio: float = 1.0`, `_boss_remaining_hp: float = 0.0`, `_wave_count: int`.
  - Listen to `wave_started`, `wave_enemy_count`, `wave_cleared`, `boss_spawned`, `boss_hp_changed`, `player_grazed`.
  - Compute `get_run_progress() -> float`:
    - Completed waves weight + current wave fractional weight (`clampf(kills / total, 0.0, 1.0)` for regular wave, or `1.5 * (1.0 - _boss_hp_ratio)` for boss wave), divided by `_total_wave_weight`, clamped `0.0..0.99` on defeat (`1.0` on win).
  - Compute `get_progress_detail(won: bool) -> String`:
    - If `won`: `"100%  •  SECTOR CLEARED"`
    - If `_boss_spawned`: `"%d%%  •  Boss had %d HP left!" % [int(roundf(progress * 100.0)), ceili(_boss_remaining_hp)]`
    - Else: `"%d%%  •  Wave %d / %d" % [int(roundf(progress * 100.0)), clampi(_current_wave_number, 1, maxi(_wave_count, 1)), maxi(_wave_count, 1)]`
  - Add `get_combo_ratio() -> float` (`clampf(_combo_timer / COMBO_WINDOW_SECONDS, 0.0, 1.0)` if `_combo > 0` else `0.0`) and `get_multiplier() -> int`.
  - On `_on_player_grazed(world_position, graze_count)`:
    - Award `60` base score via `_award_score(60, world_position)` (refills combo timer & scales multiplier!).
    - Every 3rd graze (`graze_count % 3 == 0`): `GameState.add_coins(1)` and emit gold `"+1 COIN"` callout slightly above `"GRAZE!"`.
  - Include `"run_progress"`, `"previous_best_progress"`, `"best_progress"`, `"is_new_best_progress"`, `"progress_detail"`, `"graze_count"` in `finalize_run()` summary dictionary.
  - On `fortress_cream` synergy heal bonus: expose `add_bonus_score(points: int) -> void`.

### 7. Graze Detection, RunMod Combat Hooks & Reset (`player.gd`, `player_bullet.gd`, `enemy_bullet.gd`, `milk_mine.gd`, `meteor.gd`)
- **`enemy_bullet.gd`**: Add `var activation_id: int = 0` incremented on every `activate(...)` so `Player` can track grazed pooled bullets uniquely without stale IDs.
- **`player_bullet.gd`**:
  - Extend `activate(pos, velocity, bullet_damage, weapon = null, bounces: int = 0, extra_pierce: int = 0, tint_override: Color = Color.WHITE)` with default values so existing callers never break.
  - If `_bounces_left > 0`: when `global_position.y` hits top/bottom viewport margin (`viewport.position.y + 56.0` or `viewport.end.y - 12.0`), reflect `_velocity.y = -_velocity.y`, update `global_rotation = _velocity.angle()`, decrement `_bounces_left`, clamp Y inside bounds.
  - Update `bullet_pool.gd` `spawn_bullet(...)` to forward those optional parameters + add `reset_all() -> void` that deactivates all active bullets cleanly.
- **`player.gd`**:
  - Add optional `@export var run_mod_manager: RunModManager`, `@export var enemy_bullet_pool: EnemyBulletPool`, `@export var score_tracker: ScoreTracker`.
  - Look up `GrazeHalo` safely via `get_node_or_null("GrazeHalo") as Area2D` in `_ready()` (so it won't fail before AGY wires `player.tscn` in Wave B1, and works immediately once wired!).
  - **Graze logic:**
    - When an `EnemyBullet`, `Meteor`, or `MilkMine` enters `GrazeHalo`, build a unique key (`"%d:%d" % [id, bullet.activation_id]` for `EnemyBullet`, `str(id)` for `Meteor`/`MilkMine`). If not already grazed, record a pending graze `{ "key": key, "pos": area.global_position, "timer": 0.08 }`.
    - In `_physics_process(delta)`: decrement pending timers; if player took hull damage (`_last_hull_hit_time`), cancel pending grazes from that frame/window! When a pending graze's timer reaches `0.0` while alive & unhit, confirm it: increment `_graze_count`, emit `EventBus.player_grazed.emit(global_position, _graze_count)`, emit `"GRAZE!"` callout in `#60A5FA`.
    - Prune old graze keys periodically (e.g., clear dictionary if size > 128).
  - **RunMod hooks in `player.gd`:**
    - `ricochet_milk`: pass `bounces = 1` when spawning bullets.
    - `combo_overclock`: when `score_tracker != null and score_tracker.get_multiplier() >= 3`, multiply effective fire rate by `1.28` and pass warm gold tint `Color("#FFE082")` to bullets.
    - `glass_cannon`: multiply outgoing bullet damage by `1.40`; multiply incoming hull damage (when not blocked by shield) to `2`.
    - `vampire_cream`: track `_vampire_kills` on `EventBus.enemy_killed`; every `8` kills heal `+1 HP` (or Shield if full) + callout (`"+1 HP"` / `"SHIELD!"`). If `fortress_cream` synergy active, also trigger mini `TimeManager.trigger_time_slow(0.55, 0.6)` + `score_tracker.add_bonus_score(150)`.
    - `graze_shield`: every `6` grazes, erase enemy bullets within `120px` of player, deal `2.0` damage to enemies within `140px`, emit `"STATIC ZAP!"` callout & `AudioManager.play_sfx("spell_emp", 0.12, -5.0)`. If `fortress_cream`, also `+150` bonus score & mini slow.
    - `second_wind`: on taking hull damage (and surviving), erase enemy bullets within `180px`, set `_damage_invuln_left = 1.2` (skipping contact/bullet damage while `_damage_invuln_left > 0`), emit `"BARRIER!"` callout.
    - `lucky_magnet`: when selected, immediately increase `_magnet_shape.shape.radius` by `70.0`; on coin collection in `Player` (or via `Coin.collect()`), every 4th coin grants `+1` bonus coin (`"+2"` feel).
    - `spell_recycler`: when selected, if total charges across all 3 spells is `0`, call `GameState.add_spell_charge("nova_bomb", 1)` + `"FREE NOVA +1"` callout.
    - `super_nova_rounds` (2× STRIKE synergy): every 5th volley adds a center golden mega-bolt (`damage * 2.2`, `extra_pierce = 2`, `tint = Color("#FFD166")`).
    - `fortress_cream` (2× GUARD synergy): on unlock, immediately set `_has_shield = true`, emit `EventBus.shield_changed.emit(true)`.
  - **`reset_for_run() -> void`**:
    - Re-reads `GameState.get_equipped_ship()` and shop upgrades (resetting `_magnet_shape.shape.radius` from a saved `_base_magnet_radius`), restores `max_hp` & `current_hp = max_hp`, resets `_has_shield`, `_weapon_remaining`, `_double_attack_left`, `_hit_flash_left`, `_meteor_invuln_left`, `_damage_invuln_left`, `_level_clear_active = false`, `_active_touch_index = -1`, `_graze_count = 0`, `_vampire_kills = 0`, `_shot_counter = 0`, `_pending_grazes.clear()`, `_grazed_keys.clear()`, `_sprite.rotation_degrees = 0.0`, `modulate.a = 1.0`.
    - Resets position to start lane, re-emits `player_health_changed`, `shield_changed`, and `_publish_weapon()`.
- **`milk_mine.gd` & `meteor.gd`**:
  - When destroyed by player damage (`_hp <= 0.0`, NOT proximity burst or player collision): check if `RunModManager` (in group `&"run_mod_manager"`) has `"mine_hijacker"`. If so, spawn 4 diagonal friendly bullets via the `BulletPool` (in group `&"bullet_pool"`) at speed `480.0`, damage `2.0` (`4.0` if `jackpot_cascade` synergy!), gold tint!

### 8. Clean In-Memory Reset Across Pools, Spawners, VFX & Main
- Add group `&"bullet_pool"` to `bullet_pool.gd` and `reset_all() -> void`.
- Add `reset_all() -> void` to `enemy_bullet_pool.gd`, `coin_pool.gd`, `powerup_spawner.gd` (deletes active `PowerupPickup` children + resets `_enemies_remaining = 0`), `vfx_manager.gd` (kills active shake tween, resets camera offset, frees active `CPUParticles2D` & `FloatingText` children, resets `_ignore_initial_coins_changed = true`).
- Add `refresh_theme() -> void` to `scrolling_background.gd` (re-checks `GameState.current_level_index >= 3` and updates Sector 2 tint & asteroid spawns cleanly on Next Level without reload!).
- Add `reset_for_level(next_level_data: LevelData) -> void` to `wave_spawner.gd` (frees all child enemies/bosses, clears `_spawn_positions`, resets `_wave_index = 0`, `_spawned_count = 0`, `_seconds_remaining = 0.0`, `_wave_cleared = false`, re-enables physics process).
- Add `reset_for_level(next_level_number: int) -> void` to `meteor_spawner.gd` (clears warnings/stagger, updates `level_number`, re-runs `_configure_level()`).
- In `scenes/main/main.gd`:
  - Connect `EventBus.wave_cleared` -> if `wave_number <= 2` and `wave_number < total_waves` and `is_instance_valid(_run_mod_manager)`, schedule/trigger the Dairy Draft cleanly (pause tree & call `_run_mod_manager.request_draft()`, and on `EventBus.run_mod_selected`, unpause tree if not finished!).
  - Connect `EventBus.instant_retry_requested` -> call `reset_run_in_memory()`.
  - Implement `reset_run_in_memory() -> void` and call it from `_restart_run()` instead of `reload_current_scene()`!
  - Make `_hud.reset_for_run()` safe via `if _hud.has_method("reset_for_run"): _hud.call("reset_for_run")` so Wave A1 compiles cleanly even before AGY adds `reset_for_run()` to `hud.gd` in Wave B1!
  - Make `_run_mod_manager` lookup safe via `get_node_or_null("RunModManager") as RunModManager` (and if null before Wave B1 wires `main.tscn`, instantiate one cleanly or guard null checks).
  - Also update `_notification(NOTIFICATION_WM_GO_BACK_REQUEST)` and `ui_cancel` so pressing Back/Esc while a Dairy Draft is open does NOT toggle pause over the draft!

## Completion Report
Run `git status -s` and `git diff --stat` when done and summarize all created/edited files. Do NOT run `git commit` or `Godot --headless` (AGY will wire `.tscn` and run the verification gate).
