# Handoff: Pass 5.2 Wave B1 — Diagonal Dairy Meteor Rain Hazard

## Role & Rules
- Follow `AGENTS.md`, `ARCHITECTURE.md`, `GAME_DESIGN.md`, and `ART_DIRECTION.md`.
- Engine: **Godot 4.8**, strictly typed GDScript, zero warnings, zero ObjectDB leaks.
- All world entities (`Meteor`, `MeteorSpawner` timers & warning animations) MUST use `TimeManager.get_world_delta(delta)`.
- Cross-system communication goes through `EventBus` signals.
- Do NOT modify `assets/` images/SVGs/WAVs, `scenes/ui/*`, `project.godot`, or `docs/changelog.md`.
- Do NOT run `git commit`, `git push`, or `Godot --headless` (AGY will run all Godot verification gates after B1 finishes).

## Allowed Files to Create / Edit (ONLY these files)
1. `[NEW]` `scenes/hazards/meteor.gd`
2. `[NEW]` `scenes/hazards/meteor.tscn`
3. `[NEW]` `scenes/hazards/meteor_spawner.gd`
4. `[MODIFY]` `autoloads/event_bus.gd`
5. `[MODIFY]` `scenes/vfx/vfx_manager.gd`
6. `[MODIFY]` `scenes/projectiles/player_bullet.gd`
7. `[MODIFY]` `scenes/spells/nova_bomb.gd`
8. `[MODIFY]` `scenes/player/player.gd`
9. `[MODIFY]` `scenes/main/main.tscn` (explicitly authorized for Wave B1: add pausable `Hazards` + `MeteorSpawner` nodes; AGY is not editing `main.tscn`)
10. `[MODIFY]` `scenes/main/main.gd`

## Requirements

### 1. Destructible Diagonal Meteor (`scenes/hazards/meteor.tscn`, `scenes/hazards/meteor.gd`)
- `class_name Meteor extends Area2D`
- `collision_layer = 4` (Enemies layer — masked by Layer 2 player projectiles), `collision_mask = 1` (Player), `monitoring = false`, `z_index = 2`.
- Add to group `&"hazards"` in `_ready()`.
- Two variants using existing imported PNGs:
  - Rock variant (`res://assets/sprites/hazards/meteor_rock.png`): `2.0 HP`, target display width `~66px`, tint color `#FF9F1C` for pop VFX.
  - Milk Block variant (`res://assets/sprites/hazards/meteor_milk_block.png`): `3.0 HP`, target display width `~74px`, tint color `#FFF9F0` for pop VFX.
- Expose clean setup method `configure(velocity: Vector2, is_milk_block: bool) -> void` (sets sprite texture, scales sprite cleanly to target width, sets `CircleShape2D` radius `~target_width * 0.40`, sets `_hp`, `_velocity`, `_spin_speed`, `_pop_tint`).
- Movement & spin in `_physics_process(delta: float)` MUST use `var world_delta: float = TimeManager.get_world_delta(delta)`:
  - `if world_delta <= 0.0: return`
  - Move `global_position += _velocity * world_delta`, rotate `_sprite.rotation += _spin_speed * world_delta`.
  - Cleanly `queue_free()` when outside `get_viewport_rect().grow(EXIT_MARGIN)` (`EXIT_MARGIN = 140.0`) after entering the screen (or once `global_position.x < viewport.position.x - 120.0` or `global_position.y > viewport.end.y + 120.0` or `global_position.y < viewport.position.y - 160.0` when moving upward).
- Hit flash & destruction:
  - `take_damage(amount: float) -> void`: brief white flash (`~0.08s`, using world delta), plays `"enemy_hit"` SFX on non-lethal hit. When `_hp <= 0.0`: plays `"enemy_pop"` SFX, emits `EventBus.meteor_destroyed.emit(global_position, _pop_tint)`, has a ~35% bonus coin drop chance (`EventBus.coin_drop_requested.emit(global_position, 1)`), and calls `queue_free()`.
  - `shatter_on_player_contact() -> void`: cleanly pops the meteor (`EventBus.meteor_destroyed.emit(global_position, _pop_tint)`, `queue_free()`) without dropping coins when colliding with the player.

### 2. Meteor Spawner with Edge Warning Telegraph (`scenes/hazards/meteor_spawner.gd`)
- `class_name MeteorSpawner extends Node2D`
- `@export var hazards_container: Node2D`
- `@export var level_number: int = 1`
- Difficulty cadence by `level_number`:
  - **Level 1 (`level_number <= 1`):** completely disabled (`set_physics_process(false)` / spawns nothing).
  - **Levels 2–3:** light cadence (interval `4.2s–5.8s`, speed `220–265 px/s`).
  - **Levels 4–6 (Sector 2):** stronger/faster cadence (interval `2.4s–3.6s`, speed `275–340 px/s`, ~30% chance to queue a staggered 2nd meteor `0.45s` later).
- Diagonal trajectory & `~0.6s` edge warning marker:
  - Uses `TimeManager.get_world_delta(delta)` for spawn timer AND warning countdown!
  - Picks an entry point along the upper-right or right edge of live `get_viewport_rect()` (e.g., top edge `x in [45%..95%]` angling down-left `~125°–155°`, or right edge `y in [12%..45%]` angling down-left `~145°–168°`), ensuring meteors cross the playable field diagonally so X/Y movement can cleanly dodge or shoot them.
  - Before spawning, records a pending warning entry for `WARNING_DURATION = 0.6` seconds and draws a crisp flashing coral-orange (`#FF5C77` / `#FF9F1C`) edge chevron + `"!"` warning marker clamped right inside the viewport edge via `_draw()` (calling `queue_redraw()` while any warnings are active).
  - When a warning's timer expires, spawns the `Meteor` just outside the viewport edge aimed cleanly through that entry point, adds it to `hazards_container`, and removes the warning.
- Connects to `EventBus.level_completed` (and provides `stop_and_clear()`): stops spawning immediately and clears pending warnings (`queue_redraw()`).

### 3. EventBus, VFX, Combat & Player Contact Invulnerability
- **`autoloads/event_bus.gd`**:
  - Add `@warning_ignore("unused_signal") signal meteor_destroyed(world_position: Vector2, tint: Color)`.
- **`scenes/vfx/vfx_manager.gd`**:
  - Connect `EventBus.meteor_destroyed` to `_on_meteor_destroyed`, emitting a crisp particle burst (`12` `PARTICLE_CIRCLE` particles in `tint`).
- **`scenes/projectiles/player_bullet.gd`**:
  - In `_on_area_entered`, also handle `elif area is Meteor:` (applying `meteor.take_damage(damage)` with `_hit_enemies` deduplication and pierce support).
- **`scenes/spells/nova_bomb.gd`**:
  - In `_detonate()`, also iterate `get_tree().get_nodes_in_group(&"hazards")`; for every live `Meteor` within `BLAST_RADIUS`, call `meteor.take_damage(ENEMY_DAMAGE)`.
- **`scenes/player/player.gd`**:
  - Add brief invulnerability frames on `Meteor` contact:
    - `const METEOR_INVULN_SECONDS: float = 0.65`
    - `var _meteor_invuln_left: float = 0.0` (decremented by `delta` in `_physics_process(delta)`, with subtle blink feedback while active).
    - In `_on_area_entered(area: Area2D)`, add `elif area is Meteor:`:
      - If `_meteor_invuln_left <= 0.0` and not `_level_clear_active` and `current_hp > 0`:
        - `_meteor_invuln_left = METEOR_INVULN_SECONDS`
        - `_take_damage(1)`
        - `(area as Meteor).shatter_on_player_contact()`
      - (Preserves existing enemy/bullet contact behavior while guaranteeing player invulnerability frames on meteor contact!)

### 4. Wire into `scenes/main/main.tscn` and `scenes/main/main.gd`
- In `scenes/main/main.tscn`:
  - Add `[ext_resource type="Script" path="res://scenes/hazards/meteor_spawner.gd" ...]` (update `load_steps` accurately!).
  - Add `[node name="Hazards" type="Node2D" parent="."]` with `process_mode = 1`.
  - Add `[node name="MeteorSpawner" type="Node2D" parent="." node_paths=PackedStringArray("hazards_container")]` with `process_mode = 1`, `script = ExtResource(...)`, `hazards_container = NodePath("../Hazards")`.
- In `scenes/main/main.gd`:
  - Reference `@onready var _hazards: Node2D = $Hazards` and `@onready var _meteor_spawner: MeteorSpawner = $MeteorSpawner`.
  - In `_ready()`: pass `_meteor_spawner.level_number = _level_number` (after `_level_number = _wave_spawner.level_data.level_number`).
  - Add `_clear_active_hazards()` that calls `_meteor_spawner.stop_and_clear()` and `queue_free()`s all children of `_hazards`; call it in `_on_level_completed()` and `_open_level_select()`.

## Acceptance Criteria & Reporting
- All GDScript strictly typed, zero warnings, zero ObjectDB leaks, `TimeManager.get_world_delta(delta)` used for all meteor/spawner world timing.
- Run `git status -s` and `git diff --stat` and confirm ONLY the authorized files above were created/modified. Report modified files and any notes.
