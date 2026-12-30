# Handoff: Pass 6.1 Wave A2 — Sectors 3 & 4 (Levels 7–12, 3 Enemies, 2 Bosses, Scalable Architecture)

Read `AGENTS.md`, `ARCHITECTURE.md`, `GAME_DESIGN.md`, `ART_DIRECTION.md`, and `docs/PASS_6_1_PLAN.md` before editing.

## Strict Rules
- **Engine:** Godot 4.8, strictly typed GDScript, zero warnings, zero ObjectDB leaks.
- **GDScript 4 traps to avoid:** Never assign a ternary expression (`[...] if x else [...]`) to a typed `Array[T]`; never use `==` or `!=` directly on `Vector2` `position`/`global_position` (use `absf(...) <= 0.5`); never use hex strings inside `.tres` `Color(...)` constructors (use floats `Color(r, g, b, a)`); inside `.tres` use `PackedInt32Array(0, 5)` without square brackets!
- Use `TimeManager.get_world_delta(delta)` for all world entities; communicate via `EventBus`.
- **Single-Writer Scope:** Edit/create ONLY the files listed below. Do **NOT** touch `.tscn` files, `assets/`, `scenes/ui/`, or `docs/changelog.md` (AGY owns assets and UI files).
- Do NOT run `git commit`, `git push`, `Godot --headless`, or throwaway probe scripts.

## Asset Paths (Being Generated in Parallel by AGY Wave A1 — Reference These Exact Paths)
- `res://assets/sprites/characters/enemy_cow_splitter.png`
- `res://assets/sprites/characters/enemy_cow_paladin.png`
- `res://assets/sprites/characters/enemy_cow_cryo.png`
- `res://assets/sprites/characters/boss_cheddar_dreadnought.png`
- `res://assets/sprites/characters/boss_cryo_sovereign.png`
- `res://assets/sprites/projectiles/bullet_frost_shard.svg`
- `res://assets/sprites/background/cheddar_ring.svg`
- `res://assets/sprites/background/ice_crystals.svg`
- `res://assets/sprites/ui/planet_01.png` through `res://assets/sprites/ui/planet_12.png`

## Allowed Files
### Create
- `resources/enemies/cow_splitter.tres`
- `resources/enemies/cow_paladin.tres`
- `resources/enemies/cow_cryo.tres`
- `resources/enemies/boss_cheddar_dreadnought.tres`
- `resources/enemies/boss_cryo_sovereign.tres`
- `resources/levels/level_07.tres`
- `resources/levels/level_08.tres`
- `resources/levels/level_09.tres`
- `resources/levels/level_10.tres`
- `resources/levels/level_11.tres`
- `resources/levels/level_12.tres`
- `resources/achievements/dreadnought_crusher.tres`
- `resources/achievements/sovereign_slayer.tres`
- `resources/achievements/cosmos_master.tres`
- `resources/achievements/overdrive_ace.tres`

### Edit
- `resources/level_data.gd`
- `resources/enemy_data.gd`
- `resources/boss_data.gd`
- `resources/achievement_data.gd`
- `resources/levels/level_01.tres`
- `resources/levels/level_02.tres`
- `resources/levels/level_03.tres`
- `resources/levels/level_04.tres`
- `resources/levels/level_05.tres`
- `resources/levels/level_06.tres`
- `autoloads/game_state.gd`
- `scenes/enemies/base_enemy.gd`
- `scenes/enemies/boss_enemy.gd`
- `scenes/enemies/wave_spawner.gd`
- `scenes/main/score_tracker.gd`
- `scenes/main/scrolling_background.gd`
- `scenes/hazards/meteor_spawner.gd`
- `scenes/main/main.gd`

---

## Detailed Requirements

### 1. Scalable Resource Definitions
- **`resources/level_data.gd`:**
  - Add `@export var sector_title: String = "DAIRY SPACE"`
  - Add `@export var sector_accent: Color = Color(0.18, 0.77, 0.71, 1.0)`
  - Add `@export var planet_texture: Texture2D`
- Populate `sector_theme`, `sector_title`, `sector_accent`, and `planet_texture` on `level_01.tres`–`level_06.tres` (preserving all existing waves/elites/bosses!) AND on new `level_07.tres`–`level_12.tres`:
  - Sector 1 (L1–L3): `sector_theme = 1`, `sector_title = "DAIRY SPACE"`, `sector_accent = Color(0.18, 0.769, 0.714, 1)`, `planet_01.png`–`planet_03.png`
  - Sector 2 (L4–L6): `sector_theme = 2`, `sector_title = "THE MILKY BELT"`, `sector_accent = Color(0.655, 0.545, 0.98, 1)`, `planet_04.png`–`planet_06.png`
  - Sector 3 (L7–L9): `sector_theme = 3`, `sector_title = "THE CHEDDAR NEBULA"`, `sector_accent = Color(0.961, 0.62, 0.043, 1)`, `planet_07.png`–`planet_09.png`
  - Sector 4 (L10–L12): `sector_theme = 4`, `sector_title = "THE FROZEN CREAMERY"`, `sector_accent = Color(0.22, 0.741, 0.973, 1)`, `planet_10.png`–`planet_12.png`
- **`resources/enemy_data.gd`:**
  - Extend `enum BehaviorType { STANDARD, BULL_CHARGER, MILK_BOMBER, SNIPER_COW, SPLITTER_COW, SHIELD_PALADIN, CRYO_COW }`
- **`resources/boss_data.gd`:**
  - Extend `enum BossArchetype { CRUISER, CARRIER, DREADNOUGHT, SOVEREIGN }`
- **`resources/achievement_data.gd`:**
  - Extend `enum MetricType` with `BOSS_THREE_DEFEATED`, `BOSS_FOUR_DEFEATED`, `HARD_MODE_CLEAR`.

### 2. Three New Enemy Archetypes & Resources
Create `.tres` files under `resources/enemies/`:
- **`cow_splitter.tres`** (`BehaviorType.SPLITTER_COW`, `enemy_cow_splitter.png`, `target_width = 88.0`, `max_hp = 13.0`, `speed = 165.0`, `move_pattern = SINE_WAVE`, `sine_amplitude = 46.0`, `sine_frequency = 0.34`, `projectile_speed = 180.0`, `coin_value = 3`, `contact_damage = 1`, `color = Color(0.961, 0.62, 0.043, 1)`).
- **`cow_paladin.tres`** (`BehaviorType.SHIELD_PALADIN`, `enemy_cow_paladin.png`, `target_width = 96.0`, `max_hp = 18.0`, `speed = 210.0`, `move_pattern = FORMATION_SHOOTER`, `can_shoot = true`, `fire_interval = 1.75`, `projectile_speed = 310.0`, `hold_x_min = 900.0`, `hold_x_max = 1090.0`, `coin_value = 4`, `contact_damage = 1`, `color = Color(1, 0.82, 0.4, 1)`).
- **`cow_cryo.tres`** (`BehaviorType.CRYO_COW`, `enemy_cow_cryo.png`, `target_width = 92.0`, `max_hp = 15.0`, `speed = 215.0`, `move_pattern = FORMATION_SHOOTER`, `can_shoot = true`, `fire_interval = 1.85`, `projectile_speed = 335.0`, `hold_x_min = 880.0`, `hold_x_max = 1100.0`, `coin_value = 4`, `contact_damage = 1`, `color = Color(0.22, 0.741, 0.973, 1)`, `projectile_texture = bullet_frost_shard.svg`).

Implement their behaviors cleanly in **`scenes/enemies/base_enemy.gd`** (and include `SHIELD_PALADIN` & `CRYO_COW` in `_uses_hold_column()` and `wave_spawner.gd`'s hold-column assignment!):
- **`SPLITTER_COW`:** Moves along sine wave like standard weaver (wraps if offscreen left); below 40% HP subtly pulses warm gold tint as telegraph; on death (`_hp == 0.0`, ONLY if `_stun_remaining <= 0.0`!), bursts a 6-way radial ring (`8-way` if `is_elite`) of milk orbs at `_get_effective_projectile_speed(enemy_data.projectile_speed)`.
- **`SHIELD_PALADIN`:** Approaches `_hold_x`; once in position, alternates `_paladin_shield_up: bool` between **Shield Up (`2.4s`)** and **Vulnerable (`2.2s`)** while gently bobbing vertically.
  - While `_paladin_shield_up` is true: draw a glowing golden curved front shield arc on the left side of the paladin in `_draw()`; in `take_damage(amount)`, reduce incoming damage to `amount * 0.35` (and if `amount >= 8.0` like Nova Bomb, crack the shield immediately!).
  - In `apply_stun(duration)`: immediately drop `_paladin_shield_up = false` and reset timer to vulnerable!
  - Fires a 2-shot aimed burst (`3-shot` if `is_elite`) on `_fire_when_ready`.
- **`CRYO_COW`:** Approaches `_hold_x`, then patrols smoothly up/down within safe Y bounds (`speed = 95 px/s`), firing crisp **3-way staggered frost fans** (`-13°`, `0°`, `+13°`, or 5-way if `is_elite`) using `enemy_data.projectile_texture` (`bullet_frost_shard.svg`)!

### 3. Two New Bosses (`boss_cheddar_dreadnought.tres`, `boss_cryo_sovereign.tres`, `boss_enemy.gd`)
Create under `resources/enemies/`:
- **`boss_cheddar_dreadnought.tres`** (`BossArchetype.DREADNOUGHT`, `display_name = "CHEDDAR DREADNOUGHT"`, `boss_cheddar_dreadnought.png`, `target_width = 310.0`, `max_hp = 340.0`, `speed = 230.0`, `can_shoot = true`, `fire_interval = 1.95`, `projectile_speed = 380.0`, `patrol_speed = 96.0`, `phase_two_speed_multiplier = 1.28`, `phase_one_accent = Color(1, 1, 1, 1)`, `phase_two_accent = Color(1, 0.80, 0.56, 1)`, `volley_step_degrees = 12.0`, `spawns_minions = true`, `minion_data = cow_splitter.tres`, `max_active_minions = 3`, `cannon_muzzle_offset = Vector2(-140, 0)`, `projectile_texture = bullet_sniper_rail.svg`).
- **`boss_cryo_sovereign.tres`** (`BossArchetype.SOVEREIGN`, `display_name = "CRYO-CREAM SOVEREIGN"`, `boss_cryo_sovereign.png`, `target_width = 320.0`, `max_hp = 430.0`, `speed = 225.0`, `can_shoot = true`, `fire_interval = 1.85`, `projectile_speed = 395.0`, `patrol_speed = 104.0`, `phase_two_speed_multiplier = 1.30`, `phase_one_accent = Color(1, 1, 1, 1)`, `phase_two_accent = Color(0.78, 0.90, 1.0, 1)`, `volley_step_degrees = 11.0`, `beam_width = 58.0`, `spawns_minions = true`, `fires_mine_salvo = true`, `minion_data = cow_cryo.tres`, `max_active_minions = 3`, `cannon_muzzle_offset = Vector2(-142, 0)`, `projectile_texture = bullet_frost_shard.svg`).

Implement both boss cycles cleanly in **`scenes/enemies/boss_enemy.gd`** (keeping `CRUISER` and `CARRIER` unchanged, using `0.5px` float tolerances everywhere, and using `load()` — never `preload()` — for `base_enemy.tscn`!):
- **`DREADNOUGHT` (`_start_dreadnought_attack()`):** 3-step cycle:
  - Step 0: **Radial Cheese-Wheel Spiral** — fires an 8-orb ring (`10-orb` in Phase 2) rotated by an advancing phase offset (`_spiral_angle += 0.38`) at `0.72×` effective projectile speed.
  - Step 1: **Twin Rail-Cannon Lock** — enters a short `0.75s` telegraph (`AttackState.RAIL_WARNING`, drawing two horizontal sky-blue→coral laser lines at `y = -62` and `y = +62` in `_draw()`) then fires twin high-speed rail bolts (`680 px/s` × hard mult, `bullet_sniper_rail.svg`)!
  - Step 2: **Splitter Escort Drop** — deploys 1–2 `cow_splitter` escorts (capped `<= max_active_minions`), falling back to the spiral ring if capped.
- **`SOVEREIGN` (`_start_sovereign_attack()`):** 3-step cycle:
  - Step 0: **Glacial Fan Cascade** — fires a 5-way aimed frost-shard fan (`bullet_frost_shard.svg`), and in Phase 2 fires a wider 6-way crisp fan!
  - Step 1: **Freezing Milk-Beam** — uses the existing `_beam.warn(length, _boss_data.beam_width)` + `BEAM_WARNING` → `BEAM_ACTIVE` state machine cleanly!
  - Step 2: **Cryo Mine & Escort Barrage** — launches 1–2 drifting `MilkMine`s AND deploys 1 `cow_cryo` escort if under `max_active_minions`.

### 4. Six New 5-Wave Levels (`level_07.tres`–`level_12.tres`)
All 6 follow our Pass 5.6 5-wave standard (`spawn_interval` `0.28–0.42s`, `delay_after_wave` `0.95–1.15s`, `3.0s` on Wave 5 non-boss, `1.6s` pre-boss, `guaranteed_drop = true` on Wave 2 & Wave 4 ONLY, Elite Commanders on Wave 5 of non-boss levels using `PackedInt32Array(0, 5)` without brackets!):
- **`level_07.tres` — "FONDUE FRONTIER" (Sector 3):** 5 waves introducing `cow_splitter` + drones/weavers/turrets; Wave 5 led by Elite `cow_splitter` + Elite `turret_shooter`.
- **`level_08.tres` — "GOLDEN BASTION" (Sector 3):** 5 waves introducing `cow_paladin` + `cow_splitter` + `cow_sniper`; Wave 5 led by 2 Elite `cow_paladin`s.
- **`level_09.tres` — "CHEDDAR DREADNOUGHT" (Sector 3 Boss):** 4 tough Sector 3 prelude waves + **Boss 3 (`boss_cheddar_dreadnought.tres`)**.
- **`level_10.tres` — "GLACIER PASTURE" (Sector 4):** 5 waves introducing `cow_cryo` + `cow_paladin` + `bull_charger`; Wave 5 led by Elite `cow_cryo` + Elite `cow_paladin`.
- **`level_11.tres` — "PERMAFROST ARMADA" (Sector 4):** 5 intense mixed waves (`cow_cryo`, `cow_bomber`, `cow_sniper`, `cow_splitter`, `cow_paladin`); Wave 5 led by Elite `cow_cryo` + Elite `cow_sniper`.
- **`level_12.tres` — "CRYO SOVEREIGN" (Sector 4 Boss):** 4 fierce Sector 4 prelude waves + **Boss 4 (`boss_cryo_sovereign.tres`)**.

### 5. Non-Final-Level GameState, Milestones, Scoring, Background, Meteors & Main
- **`autoloads/game_state.gd`:**
  - Register `level_07.tres`–`level_12.tres` in `LEVELS` (12 levels total -> `get_max_total_stars()` automatically becomes `36`).
  - Add `func has_next_level(level_number: int) -> bool: return level_number < LEVELS.size()`. Keep `is_final_level(level_number: int) -> bool: return not has_next_level(level_number)` as a clean wrapper so nothing breaks before AGY updates UI in Wave B1.
  - In `advance_level()`: `var next_level: int = current_level + 1 if has_next_level(current_level) else current_level` (do NOT loop back to Level 1!).
  - Add `"boss_3_defeated": 0`, `"boss_4_defeated": 0`, `"hard_mode_clears": 0` to `DEFAULT_CAREER_STATS` (backward-compatible in `load_game()`, reset in `reset_save()`).
  - Track `BossArchetype.DREADNOUGHT -> "boss_3_defeated"`, `BossArchetype.SOVEREIGN -> "boss_4_defeated"` in `_on_enemy_killed`, and increment `"hard_mode_clears"` in `_on_run_summary_ready` when `won` and `is_hard_mode()`!
  - Register the 4 new achievement `.tres` files in `ACHIEVEMENT_DEFINITIONS`:
    - `dreadnought_crusher.tres` (`BOSS_THREE_DEFEATED`, target `1`, `+250` coins, `+1` `nova_bomb`)
    - `sovereign_slayer.tres` (`BOSS_FOUR_DEFEATED`, target `1`, `+350` coins, `+1` `orbital_wingman`)
    - `cosmos_master.tres` (`TOTAL_STARS`, target `27`, `+300` coins)
    - `overdrive_ace.tres` (`HARD_MODE_CLEAR`, target `1`, `+200` coins, `+1` `emp_zap`)
- **`scenes/main/score_tracker.gd`:**
  - Score Boss 3 (`DREADNOUGHT`) at `3500` base score and Boss 4 (`SOVEREIGN`) at `4500` base score.
- **`scenes/main/scrolling_background.gd`:**
  - Replace `_sector_two_theme: bool` with `_sector_theme: int = 1` read from `LevelData.sector_theme` (falling back to `(GameState.current_level_index / 3) + 1`).
  - Support Sector 1 (`#121629`), Sector 2 (`#17142B` + `asteroid_belt.svg`), Sector 3 (`#221626` + warm amber nebula + `cheddar_ring.svg`), Sector 4 (`#0E1C2D` + icy cyan nebula + `ice_crystals.svg`). Keep `_hard_mode_visual` working seamlessly!
- **`scenes/hazards/meteor_spawner.gd`:**
  - Scale meteor intervals & speeds smoothly for Levels 7–9 (`interval 2.1–3.2s`, speed `450–540`, `35%` milk block) and Levels 10–12 (`interval 1.9–2.9s`, speed `470–565`, `42%` milk block).
- **`scenes/main/main.gd`:**
  - Update `F10` debug boss jump to collect all boss level numbers from `GameState.LEVELS` (`[3, 6, 9, 12]`) and cycle to the next boss level cleanly!

## Completion Report
Run `git status -s` and `git diff --stat` when done and report created/modified files. Do NOT run `git commit` or `Godot --headless` (AGY handles assets, Wave B1 UI, and headless gates).
