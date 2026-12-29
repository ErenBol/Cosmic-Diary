# Handoff: Pass 5.4 Wave A2 — Ships, Achievements, Persistence & Gameplay Perks

## Role & Rules
- Follow `AGENTS.md`, `ARCHITECTURE.md`, `GAME_DESIGN.md`, and `ART_DIRECTION.md`.
- Engine: **Godot 4.8**, strictly typed GDScript, zero warnings, zero ObjectDB leaks.
- Cross-system communication goes through `EventBus` signals.
- Persistence lives in `autoloads/game_state.gd` with strict save-before-commit on unlocks, claims, and equips.
- Do NOT touch `scenes/ui/*`, `assets/`, `project.godot`, `scenes/main/main.tscn`, or `docs/changelog.md`.
- Do NOT run `git commit`, `git push`, or `Godot --headless` (AGY runs `--import` and all headless gates after both A1 and A2 finish).

## Allowed Files to Create / Edit (ONLY these files)
1. `[NEW]` `resources/ship_data.gd`
2. `[NEW]` `resources/ships/ship_starter.tres`
3. `[NEW]` `resources/ships/ship_interceptor.tres`
4. `[NEW]` `resources/ships/ship_tanker.tres`
5. `[NEW]` `resources/ships/ship_valkyrie.tres`
6. `[NEW]` `resources/achievement_data.gd`
7. `[NEW]` `resources/achievements/first_milk_run.tres`
8. `[NEW]` `resources/achievements/sharpshooter.tres`
9. `[NEW]` `resources/achievements/untouchable_ace.tres`
10. `[NEW]` `resources/achievements/meteor_crusher.tres`
11. `[NEW]` `resources/achievements/mine_sweeper.tres`
12. `[NEW]` `resources/achievements/spellcaster.tres`
13. `[NEW]` `resources/achievements/cruiser_buster.tres`
14. `[NEW]` `resources/achievements/carrier_admiral.tres`
15. `[NEW]` `resources/achievements/star_collector.tres`
16. `[NEW]` `resources/achievements/galactic_legend.tres`
17. `[MODIFY]` `autoloads/event_bus.gd`
18. `[MODIFY]` `autoloads/game_state.gd`
19. `[MODIFY]` `scenes/player/player.gd`
20. `[MODIFY]` `scenes/main/score_tracker.gd`

## Requirements

### 1. Ship Resources (`resources/ship_data.gd`, `resources/ships/*.tres`)
Create `class_name ShipData extends Resource` with:
- `@export var ship_id: String`
- `@export var display_name: String`
- `@export var perk_summary: String`
- `@export var sprite_texture: Texture2D`
- `@export var unlock_cost: int = 0`
- `@export var unlock_stars: int = 0` (0 means starter/no star unlock; >0 means player can unlock FREE once `GameState.get_total_stars() >= unlock_stars` OR buy early with `unlock_cost` coins!)
- `@export var max_hp_mod: int = 0`
- `@export var damage_mult: float = 1.0`
- `@export var fire_rate_mult: float = 1.0`
- `@export var magnet_bonus: float = 0.0`
- `@export var drag_agility_mult: float = 1.0`
- `@export var score_mult: float = 1.0`
- `@export var starts_with_shield: bool = false`
- `@export var starting_free_spell_id: String = ""`
- `@export var accent_color: Color = Color("#2EC4B6")`

Create 4 `.tres` files under `res://resources/ships/`:
1. `ship_starter.tres`: `ship_id = "starter"`, `display_name = "Dairy Shuttle"`, `perk_summary = "Balanced starfighter. Reliable across every sector."`, `sprite_texture = res://assets/sprites/characters/player_ship.png`, `unlock_cost = 0`, `unlock_stars = 0`, all defaults, `accent_color = Color(0.18, 0.769, 0.714, 1)`.
2. `ship_interceptor.tres`: `ship_id = "interceptor"`, `display_name = "Cream Interceptor"`, `perk_summary = "+18% Fire Rate, +15% Agility, -1 Max HP."`, `sprite_texture = res://assets/sprites/characters/ship_interceptor.png`, `unlock_cost = 120`, `unlock_stars = 6`, `max_hp_mod = -1`, `fire_rate_mult = 1.18`, `drag_agility_mult = 1.15`, `accent_color = Color(0.376, 0.647, 0.98, 1)`.
3. `ship_tanker.tres`: `ship_id = "tanker"`, `display_name = "Butter Dreadnought"`, `perk_summary = "+2 Max HP, +30px Magnet, Start Shield, -8% Fire Rate."`, `sprite_texture = res://assets/sprites/characters/ship_tanker.png`, `unlock_cost = 180`, `unlock_stars = 10`, `max_hp_mod = 2`, `fire_rate_mult = 0.92`, `magnet_bonus = 30.0`, `starts_with_shield = true`, `accent_color = Color(0.886, 0.718, 0.294, 1)`.
4. `ship_valkyrie.tres`: `ship_id = "valkyrie"`, `display_name = "Nova Valkyrie"`, `perk_summary = "+15% Damage, +10% Score, +1 Free Nova each run."`, `sprite_texture = res://assets/sprites/characters/ship_valkyrie.png`, `unlock_cost = 260`, `unlock_stars = 14`, `damage_mult = 1.15`, `score_mult = 1.10`, `starting_free_spell_id = "nova_bomb"`, `accent_color = Color(1, 0.361, 0.467, 1)`.

### 2. Achievement Resources (`resources/achievement_data.gd`, `resources/achievements/*.tres`)
Create `class_name AchievementData extends Resource`:
- `enum MetricType { LEVEL_CLEAR, MAX_COMBO, ZERO_DAMAGE_CLEAR, METEORS_DESTROYED, MINES_DESTROYED, SPELLS_CAST, BOSS_ONE_DEFEATED, BOSS_TWO_DEFEATED, TOTAL_STARS }`
- `@export var id: String`
- `@export var display_name: String`
- `@export var description: String`
- `@export var metric: MetricType = MetricType.LEVEL_CLEAR`
- `@export var target_value: int = 1`
- `@export var reward_coins: int = 30`
- `@export var reward_spell_id: String = ""`
- `@export var reward_spell_count: int = 0`

Create 10 `.tres` files under `res://resources/achievements/`:
1. `first_milk_run.tres`: `id = "first_milk_run"`, `display_name = "First Milk Run"`, `description = "Clear Level 1."`, `metric = 0`, `target_value = 1`, `reward_coins = 30`.
2. `sharpshooter.tres`: `id = "sharpshooter"`, `display_name = "Sharpshooter"`, `description = "Reach an 8x kill combo in a run."`, `metric = 1`, `target_value = 8`, `reward_coins = 40`.
3. `untouchable_ace.tres`: `id = "untouchable_ace"`, `display_name = "Untouchable Ace"`, `description = "Clear any level without taking HP damage."`, `metric = 2`, `target_value = 1`, `reward_coins = 60`, `reward_spell_id = "nova_bomb"`, `reward_spell_count = 1`.
4. `meteor_crusher.tres`: `id = "meteor_crusher"`, `display_name = "Meteor Crusher"`, `description = "Destroy 10 space meteors."`, `metric = 3`, `target_value = 10`, `reward_coins = 45`.
5. `mine_sweeper.tres`: `id = "mine_sweeper"`, `display_name = "Mine Sweeper"`, `description = "Destroy 8 floating Milk Mines."`, `metric = 4`, `target_value = 8`, `reward_coins = 45`.
6. `spellcaster.tres`: `id = "spellcaster"`, `display_name = "Spellcaster"`, `description = "Cast 5 active spells in combat."`, `metric = 5`, `target_value = 5`, `reward_coins = 50`, `reward_spell_id = "emp_zap"`, `reward_spell_count = 1`.
7. `cruiser_buster.tres`: `id = "cruiser_buster"`, `display_name = "Cruiser Buster"`, `description = "Defeat Boss 1: Mega Udder-Cruiser."`, `metric = 6`, `target_value = 1`, `reward_coins = 75`.
8. `carrier_admiral.tres`: `id = "carrier_admiral"`, `display_name = "Carrier Admiral"`, `description = "Defeat Boss 2: Milk-Tank Carrier."`, `metric = 7`, `target_value = 1`, `reward_coins = 120`.
9. `star_collector.tres`: `id = "star_collector"`, `display_name = "Star Collector"`, `description = "Earn 9 total stars across sectors."`, `metric = 8`, `target_value = 9`, `reward_coins = 80`, `reward_spell_id = "orbital_wingman"`, `reward_spell_count = 1`.
10. `galactic_legend.tres`: `id = "galactic_legend"`, `display_name = "Galactic Legend"`, `description = "Earn 15 total stars across sectors."`, `metric = 8`, `target_value = 15`, `reward_coins = 150`.

### 3. EventBus Signals (`autoloads/event_bus.gd`)
Add with `@warning_ignore("unused_signal")`:
- `signal achievement_unlocked(data: AchievementData)`
- `signal achievement_claimed(achievement_id: String)`
- `signal ship_equipped(ship_id: String)`

### 4. GameState Persistence, Milestone Evaluation & Hangar Helpers (`autoloads/game_state.gd`)
- Preload `SHIP_DEFINITIONS: Array[ShipData]` (all 4 ships in order) and `ACHIEVEMENT_DEFINITIONS: Array[AchievementData]` (all 10 achievements in order).
- Add persisted state:
  - `var career_stats: Dictionary = {}` (`meteors_destroyed`, `mines_destroyed`, `spells_cast`, `boss_1_defeated`, `boss_2_defeated`, `zero_damage_clears`, `best_combo`)
  - `var unlocked_achievements: Array[String] = []`
  - `var claimed_achievements: Array[String] = []`
  - `var unlocked_ships: Array[String] = ["starter"]`
  - `var equipped_ship_id: String = "starter"`
- Connect in `_ready()` to `EventBus.enemy_killed`, `EventBus.meteor_destroyed`, `EventBus.mine_popped`, `EventBus.spell_cast`, `EventBus.score_changed`, `EventBus.run_summary_ready` to update `career_stats` and immediately call `_evaluate_achievements()`!
  - Note: For `meteor_destroyed`, ignore if `Engine.get_physics_frames()` matches a `player_hit` frame (connect `EventBus.player_hit` to record `_last_player_hit_frame`) so crashing into a meteor doesn't count as destroying it.
  - Whenever an achievement transitions to unlocked: append to `unlocked_achievements` and emit `EventBus.achievement_unlocked.emit(data)`. (Save on end-of-run/claim rather than mid-frame disk thrash, OR save safely on unlock when not inside physics? Saving on end-of-run, claim, unlock_ship, and level_completed keeps Android 60 FPS stutter-free while still persisting!)
  - Also call `_evaluate_achievements(false)` (silently, no toast!) right after `load_game()` so existing players with cleared levels / stars automatically unlock earned retroactive milestones ready to claim!
- Expose clean typed API:
  - `get_ship_data(ship_id: String) -> ShipData`
  - `get_equipped_ship() -> ShipData`
  - `is_ship_unlocked(ship_id: String) -> bool`
  - `can_unlock_ship_by_stars(data: ShipData) -> bool` (`data != null and data.unlock_stars > 0 and get_total_stars() >= data.unlock_stars`)
  - `unlock_ship(data: ShipData) -> bool`:
    - If already unlocked, return `false`.
    - Free unlock if `can_unlock_ship_by_stars(data)` (0 coins spent!); otherwise requires `coins >= data.unlock_cost` (spends `data.unlock_cost` coins).
    - Strict save-before-commit via `_write_save(...)`; on success updates `unlocked_ships`, `coins`, and auto-equips `equipped_ship_id = data.ship_id`, emitting `EventBus.ship_equipped.emit(data.ship_id)`.
  - `equip_ship(ship_id: String) -> bool`: requires `is_ship_unlocked(ship_id)`, strict save-before-commit, updates `equipped_ship_id`, emits `EventBus.ship_equipped.emit(ship_id)`.
  - `get_achievement_progress(data: AchievementData) -> int` (returns clamped `0..data.target_value` based on `data.metric`, `completed_levels`, `get_total_stars()`, and `career_stats`).
  - `is_achievement_unlocked(id: String) -> bool`
  - `is_achievement_claimed(id: String) -> bool`
  - `get_unclaimed_achievement_count() -> int`
  - `claim_achievement(data: AchievementData) -> bool`:
    - Requires unlocked and not yet claimed.
    - Computes `next_coins = coins + data.reward_coins`, `next_claimed`, and `next_spell_charges` (adding `data.reward_spell_count` clamped to spell `max_charges`, or `+10` bonus coins if spell stock is already full!).
    - Strict save-before-commit via `_write_save(...)`; on success updates live state, emits `EventBus.coins_changed` (via `coins` setter), `EventBus.spell_charges_changed` (if spell changed), and `EventBus.achievement_claimed.emit(data.id)`.
- Backward-compatible `load_game()` (missing new keys default cleanly; `"starter"` always guaranteed in `unlocked_ships`).
- `reset_save()` (`F9`): resets `career_stats`, `unlocked_achievements`, `claimed_achievements`, `unlocked_ships = ["starter"]`, `equipped_ship_id = "starter"` while preserving audio/haptics/drag settings, and emits `EventBus.ship_equipped.emit("starter")`.

### 5. Apply Equipped Ship Perks (`scenes/player/player.gd`, `scenes/main/score_tracker.gd`)
- In `scenes/player/player.gd`:
  - Read `var ship: ShipData = GameState.get_equipped_ship()` in `_ready()`.
  - If `ship != null`:
    - Swap `_sprite.texture = ship.sprite_texture` and normalize `_sprite.scale` cleanly so every ship renders at the same crisp `~88px` display width (`const TARGET_SHIP_WIDTH: float = 88.0`; `_sprite.scale = Vector2.ONE * (TARGET_SHIP_WIDTH / _sprite.texture.get_size().x)`).
    - Apply `max_hp = maxi(max_hp + GameState.get_max_hp_bonus() + ship.max_hp_mod, 2)`.
    - Apply `_damage_mult = GameState.get_damage_mult() * ship.damage_mult`.
    - Apply `_fire_rate_mult = GameState.get_fire_rate_mult() * ship.fire_rate_mult`.
    - Apply `magnet_circle.radius += GameState.get_coin_magnet_bonus() + ship.magnet_bonus`.
    - Store `_drag_agility_mult = ship.drag_agility_mult` and multiply relative drag by `GameState.get_drag_sensitivity() * _drag_agility_mult` (and keyboard speed by `_drag_agility_mult`).
    - If `ship.starts_with_shield`: set `_has_shield = true` before emitting `EventBus.shield_changed.emit(_has_shield)`.
    - If `not ship.starting_free_spell_id.is_empty()`: call `GameState.add_spell_charge(ship.starting_free_spell_id, 1)` once on `_ready()` (if below max stock, grants 1 free bonus charge for the run!).
- In `scenes/main/score_tracker.gd`:
  - Multiply awarded score in `_award_score()` by `GameState.get_equipped_ship().score_mult` (`int(roundf(float(base_score * _multiplier) * score_mult))`).

## Acceptance Criteria & Reporting
- All GDScript strictly typed, zero warnings, zero ObjectDB leaks, strict save-before-commit on claims/unlocks/equips, backward-compatible save loading.
- Run `git status -s` and `git diff --stat` and confirm ONLY the authorized files above were created/modified.
