# Handoff: Pass 5.6 Wave A1 — 5-Wave Pacing, Elites, Earned Drafts & Hard Mode Core (Codex)

Read `AGENTS.md`, `ARCHITECTURE.md`, `GAME_DESIGN.md`, `ART_DIRECTION.md`, and `docs/PASS_5_6_PLAN.md` before editing.

## Strict Rules
- **Engine:** Godot 4.8, strictly typed GDScript, zero warnings, zero ObjectDB leaks.
- Use `TimeManager.get_world_delta(delta)` for all world entities; communicate across systems via `EventBus`.
- **Single-Writer Scope:** Edit ONLY the files listed below. Do **NOT** touch `.tscn` files, `assets/`, `scenes/ui/`, or `docs/changelog.md` (AGY handles UI scenes in Wave B1).
- Do NOT run `git commit`, `git push`, or throwaway probe scripts.
- Remember Godot `.tres` format rules: `Color(r, g, b, a)` floats only (never hex strings inside `.tres`).

## Allowed Files
- `resources/wave_data.gd`
- `resources/levels/level_01.tres`
- `resources/levels/level_02.tres`
- `resources/levels/level_03.tres`
- `resources/levels/level_04.tres`
- `resources/levels/level_05.tres`
- `resources/levels/level_06.tres`
- `resources/enemies/drone_straight.tres`
- `resources/enemies/weaver_sine.tres`
- `resources/enemies/turret_shooter.tres`
- `resources/enemies/bull_charger.tres`
- `resources/enemies/cow_bomber.tres`
- `resources/enemies/cow_sniper.tres`
- `resources/enemies/boss_sentinel.tres`
- `resources/enemies/boss_milk_carrier.tres`
- `autoloads/event_bus.gd`
- `autoloads/game_state.gd`
- `scenes/enemies/base_enemy.gd`
- `scenes/enemies/boss_enemy.gd`
- `scenes/enemies/wave_spawner.gd`
- `scenes/hazards/meteor_spawner.gd`
- `scenes/pickups/powerup_spawner.gd`
- `scenes/pickups/coin_pool.gd`
- `scenes/main/score_tracker.gd`
- `scenes/main/main.gd`

---

## Detailed Requirements

### 1. WaveData (`resources/wave_data.gd`)
Add two exported fields with safe defaults:
- `@export var elite_indices: PackedInt32Array = PackedInt32Array()`
- `@export var guaranteed_drop: bool = false`
- Add helper `func is_elite_index(spawn_index: int) -> bool: return elite_indices.has(spawn_index)`

### 2. Enemy & Boss Pressure Tuning (`resources/enemies/*.tres`)
Update stats cleanly while preserving existing `ext_resource` / `script` / `texture` references:
- `drone_straight.tres`: `max_hp = 4.5`
- `weaver_sine.tres`: `max_hp = 8.0`
- `turret_shooter.tres`: `max_hp = 11.0`, `fire_interval = 1.65`, `projectile_speed = 295.0`
- `bull_charger.tres`: `max_hp = 16.0`, `telegraph_duration = 0.75`, `charge_speed = 710.0`
- `cow_bomber.tres`: `max_hp = 14.0`, `mine_drop_interval = 1.55`
- `cow_sniper.tres`: `max_hp = 12.0`, `fire_interval = 1.1`, `projectile_speed = 740.0`
- `boss_sentinel.tres`: `max_hp = 165.0`, `fire_interval = 2.4`, `projectile_speed = 395.0`
- `boss_milk_carrier.tres`: `max_hp = 260.0`, `fire_interval = 1.95`, `projectile_speed = 415.0`

### 3. 5-Wave Campaign Overhaul (`resources/levels/level_01.tres`–`level_06.tres`)
Expand EVERY level to **5 total waves** with tightened `spawn_interval` (`0.26–0.44s`), snappy `delay_after_wave` (`0.95–1.25s`, `4.0s` on final non-boss wave, `1.6s` right before a boss), `guaranteed_drop = true` ONLY on Wave 2 and Wave 4 (false on Waves 1, 3, 5), and **Elite Commanders** on Wave 5 of non-boss levels:
- **Level 1 (`MILK RUN`):** 5 waves (`7` Drones → `9` Weavers/Turrets [`guaranteed_drop=true`] → `11` Mixed V-Wedge → `12` Pincer Turret+Drone [`guaranteed_drop=true`] → `11` Escort Column with `elite_indices = PackedInt32Array([0])` where index 0 is `turret_shooter`).
- **Level 2 (`DEEP SPACE DAIRY`):** 5 waves (`10` Weavers → `12` Pincer [`guaranteed_drop=true`] → `13` Diagonal Turret+Weaver → `14` Escort Column [`guaranteed_drop=true`] → `13` Final Assault with `elite_indices = PackedInt32Array([0, 6])` where indices 0 and 6 are `turret_shooter`).
- **Level 3 (`MEGA UDDER-CRUISER`, `has_boss = true`):** 4 prelude waves (`10` → `12` [`guaranteed_drop=true`] → `13` → `14` [`guaranteed_drop=true`]) + Boss 1 (`boss_sentinel.tres`) as Wave 5.
- **Level 4 (`MILKY BELT OUTSKIRTS`):** 5 waves (`9` Drones+Bulls → `12` Weavers+Bulls+Turrets [`guaranteed_drop=true`] → `13` Bulls+Turrets+Drones → `14` Heavy Pincer [`guaranteed_drop=true`] → `13` Final Assault with `elite_indices = PackedInt32Array([0, 5])` — 1 Elite `turret_shooter` and 1 Elite `bull_charger`).
- **Level 5 (`PASTURE MINEFIELD`):** 5 waves (`10` Bombers+Drones → `12` Snipers+Weavers+Bombers [`guaranteed_drop=true`] → `13` Snipers+Bulls+Bombers → `14` Full Sector 2 Mix [`guaranteed_drop=true`] → `13` Final Assault with `elite_indices = PackedInt32Array([0, 5])` — 1 Elite `cow_sniper` and 1 Elite `cow_bomber`).
- **Level 6 (`ADMIRAL'S CARRIER`, `has_boss = true`):** 4 intense Sector 2 prelude waves (`11` → `13` [`guaranteed_drop=true`] → `14` → `15` [`guaranteed_drop=true`]) + Boss 2 (`boss_milk_carrier.tres`) as Wave 5.

### 4. EventBus & GameState Hard Mode (`autoloads/event_bus.gd`, `autoloads/game_state.gd`)
- **`event_bus.gd`:**
  - Add `@warning_ignore("unused_signal")` `signal elite_killed(world_position: Vector2)`
  - Update `signal wave_enemy_count(enemy_count: int, guaranteed_drop: bool)`
- **`game_state.gd`:**
  - Add `const DEFAULT_HARD_MODE: bool = false` and `"hard_mode": DEFAULT_HARD_MODE` inside `settings` (default, `load_game()` backward-compatible validation, preserved cleanly on `reset_save()` just like audio/haptics settings).
  - Add `func is_hard_mode() -> bool` and `func set_hard_mode(enabled: bool) -> void` (saves via `_save_settings_with_warning()`).

### 5. Elite Commanders, Late-Wave Turrets & Hard Mode Scaling (`base_enemy.gd`, `boss_enemy.gd`, `wave_spawner.gd`)
- **`base_enemy.gd`:**
  - Add `var is_elite: bool = false` and `var wave_number: int = 1`, plus `var _max_hp: float = 1.0`.
  - Constants:
    - `ELITE_SCALE_MULT: float = 1.28`
    - `ELITE_HP_MULT: float = 2.6`
    - `ELITE_FIRE_INTERVAL_MULT: float = 0.78`
    - `ELITE_TINT: Color = Color(1.18, 0.96, 0.72, 1.0)`
    - `HARD_HP_MULT: float = 1.45`
    - `HARD_BULLET_SPEED_MULT: float = 1.18`
    - `HARD_FIRE_INTERVAL_MULT: float = 0.85`
  - In `get_effective_width()`: multiply by `ELITE_SCALE_MULT` when `is_elite`.
  - In `_ready()`:
    - Compute `_max_hp = enemy_data.max_hp * (ELITE_HP_MULT if is_elite else 1.0) * (HARD_HP_MULT if GameState.is_hard_mode() else 1.0)`.
    - Set `_hp = _max_hp`.
    - Set `_visual.self_modulate = _get_idle_tint()` (`ELITE_TINT` if `is_elite` else `Color.WHITE`), and restore `_get_idle_tint()` instead of `Color.WHITE` when stun ends!
  - In `_draw()`:
    - Keep existing Bull telegraph and Sniper laser rendering.
    - When `is_elite` and not queued for deletion: draw a crisp mini HP bar centered below the enemy (`width = 58px`, `height = 5px`, dark navy track `#16192C`, golden-coral fill `#FFD166` -> `#FF5C77` by `_hp / _max_hp`). Call `queue_redraw()` in `take_damage()` when `is_elite` so the HP bar updates smoothly!
  - Attack upgrades:
    - Helper `_get_effective_fire_interval(base_interval: float) -> float`: multiplies by `(ELITE_FIRE_INTERVAL_MULT if is_elite else 1.0) * (HARD_FIRE_INTERVAL_MULT if GameState.is_hard_mode() else 1.0)`.
    - Helper `_get_effective_projectile_speed(base_speed: float) -> float`: multiplies by `(HARD_BULLET_SPEED_MULT if GameState.is_hard_mode() else 1.0)`.
    - Turret shooting (`_fire_when_ready` / `_fire_shot`):
      - If `is_elite`: fire a **3-way aimed spread** (`-14°`, `0°`, `+14°`) at effective projectile speed!
      - Else if `wave_number >= 4 or GameState.is_hard_mode()`: fire a **2-shot aimed twin fan** (`-9°`, `+9°`)!
      - Else: single aimed shot as before.
    - Sniper shooting (`_fire_sniper_rail`):
      - If `is_elite`: fire 3 rail bolts (`-10°`, `0°`, `+10°`) at effective projectile speed!
    - Bomber mine drop (`_drop_milk_mine`):
      - If `is_elite`: drop 2 vertically offset mines (`-24px`, `+24px`).
    - Bull charge speed: multiply by `(1.15 if is_elite else 1.0) * (1.10 if GameState.is_hard_mode() else 1.0)`.
  - On death (`take_damage` when `_hp == 0.0`, for non-boss `is_elite`):
    - Emit `EventBus.elite_killed.emit(global_position)`.
    - Emit `EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "ELITE DOWN!", Color("#FFD166"))`.
    - Emit 4 `EventBus.coin_drop_requested` around `global_position` (small radial offset).
- **`boss_enemy.gd`:**
  - Read `_max_hp` (inherited from `BaseEnemy._ready()`, which already applies `HARD_HP_MULT` when `GameState.is_hard_mode()` is true!) and pass `_max_hp` (NOT raw `_boss_data.max_hp`) to `EventBus.boss_spawned`, `EventBus.boss_hp_changed`, and `_is_phase_two()`!
  - Apply `HARD_FIRE_INTERVAL_MULT` to boss attack cooldowns and `HARD_BULLET_SPEED_MULT` to boss volley projectile speeds when `GameState.is_hard_mode()` is true.
- **`wave_spawner.gd`:**
  - Emit `EventBus.wave_enemy_count.emit(spawn_count, wave.guaranteed_drop)`.
  - When spawning an enemy at `index`: set `enemy.is_elite = wave.is_elite_index(index)` and `enemy.wave_number = _wave_index + 1` BEFORE `add_child(enemy)`.
  - Also account for `ELITE_SCALE_MULT` when computing `widest_enemy` / `effective_width` so Elite enemies never clip screen bounds!

### 6. Earned Dairy Draft Pacing, Powerups, Meteors, Coins & Score (`main.gd`, `powerup_spawner.gd`, `meteor_spawner.gd`, `coin_pool.gd`, `score_tracker.gd`)
- **`main.gd`:**
  - Update `_on_wave_cleared(wave_number: int)`:
    - Let `total_waves = _wave_spawner.level_data.waves.size() + int(_wave_spawner.level_data.has_boss)`.
    - Determine `should_draft`:
      - If `_level_number == 1`: `wave_number == 2` (1 clean mid-level Draft on Level 1).
      - Else: `(wave_number == 2 or wave_number == 4)` and `wave_number < total_waves`.
    - Only pause & request draft when `should_draft` is true and `_run_mod_manager.request_draft()` returns true.
- **`powerup_spawner.gd`:**
  - Update `_on_wave_enemy_count(enemy_count: int, guaranteed_drop: bool)` storing `_wave_guaranteed_drop: bool`.
  - On `_on_enemy_killed`: only guarantee a power-up on `is_final_enemy` when `_wave_guaranteed_drop` is true!
  - Connect `EventBus.elite_killed`: spawn a guaranteed power-up from `DROP_TABLE` at `world_position` (`call_deferred`).
- **`meteor_spawner.gd`:**
  - When `GameState.is_hard_mode()` is true:
    - Enable meteors even on Level 1 (light interval `randf_range(4.2, 5.6)`).
    - Multiply normal intervals by `0.78` on Levels 2–6.
    - Multiply meteor speed by `1.12`.
    - Increase stagger double-meteor chance slightly (`0.22` on L2–3, `0.42` on L4–6).
- **`coin_pool.gd`:**
  - In `_on_coin_drop_requested(world_position: Vector2, value: int)`: when `GameState.is_hard_mode()` is true, scale `effective_value = maxi(int(ceilf(float(value) * 1.5)), value + 1)` (Wait: `ceil(1 * 1.5) = 2` would double 1-coin drops; better: `var effective_value: int = int(roundf(float(value) * 1.5))` with a 50% chance to add `+1` when `value == 1`, or cleanly: `value = int(floorf(float(value) * 1.5)) + (1 if (value % 2 == 1 and randf() < 0.5) else 0)` so average coin payout is an exact `1.5×`!).
- **`score_tracker.gd`:**
  - Update `_on_wave_enemy_count(enemy_count: int, _guaranteed_drop: bool)`.
  - Connect `EventBus.elite_killed`: award `450` base score via `_award_score(450, world_position)`.
  - In `_award_score`: multiply by `1.5` when `GameState.is_hard_mode()` is true (stacked cleanly with `ship.score_mult`).
  - Also scale `score_bonus_coins` by `1.5×` (raising cap to `38` in Hard Mode) on victory!

## Completion Report
Run `git status -s` and `git diff --stat` when done and report modified files and any edge cases. Do NOT run `git commit` or `Godot --headless` (AGY handles Wave B1 UI and the headless verification gate).
