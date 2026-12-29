# Handoff: Pass 5.3 Wave A — Faster Meteors, Bigger Enemies & Combat Rebalance

## Role & Rules
- Follow `AGENTS.md`, `ARCHITECTURE.md`, `GAME_DESIGN.md`, and `ART_DIRECTION.md`.
- Engine: **Godot 4.8**, strictly typed GDScript, zero warnings, zero ObjectDB leaks.
- All world entities must use `TimeManager.get_world_delta(delta)`.
- Do NOT modify `.tscn` files, `assets/`, `scenes/ui/*`, `autoloads/*`, `project.godot`, or `docs/changelog.md`.
- Do NOT run `git commit`, `git push`, or `Godot --headless` (AGY runs all Godot verification gates).

## Allowed Files to Edit (ONLY these files)
1. `scenes/hazards/meteor.gd`
2. `scenes/hazards/meteor_spawner.gd`
3. `scenes/enemies/base_enemy.gd`
4. `scenes/enemies/boss_enemy.gd`
5. `scenes/enemies/wave_spawner.gd`
6. `scenes/spells/nova_bomb.gd`
7. `resources/weapons/basic_blaster.tres`
8. `resources/weapons/red_fan_shotgun.tres`
9. `resources/weapons/blue_piercing_lance.tres`
10. `resources/weapons/green_hyper_twin.tres`
11. `resources/weapons/white_homing_seekers.tres`
12. `resources/upgrades/firepower.tres`
13. `resources/upgrades/fire_rate.tres`
14. `resources/enemies/drone_straight.tres`
15. `resources/enemies/weaver_sine.tres`
16. `resources/enemies/turret_shooter.tres`
17. `resources/enemies/bull_charger.tres`
18. `resources/enemies/cow_bomber.tres`
19. `resources/enemies/cow_sniper.tres`
20. `resources/enemies/boss_sentinel.tres`
21. `resources/enemies/boss_milk_carrier.tres`

## Requirements

### 1. Faster, Punchier Meteors (`scenes/hazards/meteor.gd`, `scenes/hazards/meteor_spawner.gd`)
- In `scenes/hazards/meteor_spawner.gd`:
  - Update `WARNING_DURATION` from `0.6` to `0.5`.
  - Raise meteor travel speed in `_schedule_warning()`:
    - Levels 2–3 (`level_number < 4`): `randf_range(330.0, 400.0)` (was `220.0, 265.0`).
    - Levels 4–6 (`level_number >= 4`): `randf_range(420.0, 510.0)` (was `275.0, 340.0`).
- In `scenes/hazards/meteor.gd`:
  - Increase spin speed to `randf_range(-3.0, 3.0)` (avoid near-zero spin if desired, e.g. keep clean tumbling feel).
  - Increase meteor HP: Rock variant `3.0` (was `2.0`), Milk Block variant `4.5` (was `3.0`).
  - Keep `TimeManager.get_world_delta(delta)` everywhere.

### 2. Bigger, More Readable Enemies & Bosses (`base_enemy.gd`, `boss_enemy.gd`, `wave_spawner.gd`)
- In `scenes/enemies/base_enemy.gd`:
  - Update `const STANDARD_SCALE_MULT: float = 1.48` (was `1.30`).
- In `scenes/enemies/wave_spawner.gd`:
  - Update `const STANDARD_SCALE_MULT: float = 1.48` (was `1.30`) so spawn Y bounds, hold-column clamping, and minimum vertical formation spacing stay aligned with the larger enemy sprites and avoid formation overlap.
- In `scenes/enemies/boss_enemy.gd`:
  - Update `const BOSS_SCALE_MULT: float = 1.18` (was `1.05`).
  - Verify `_get_hold_x()` and `_patrol()` keep the `1.18×` boss cleanly inside viewport top/bottom/right margins on both `1280×720` and `1600×720`.

### 3. Player vs. Enemy Combat Rebalance (`.tres` resources & `nova_bomb.gd`)
- **Weapons (`resources/weapons/*.tres`):**
  - `basic_blaster.tres`: `fire_rate = 6.5` (was `8.0`)
  - `green_hyper_twin.tres`: `fire_rate = 11.5` (was `14.0`), `damage = 0.55` (was `0.65`)
  - `blue_piercing_lance.tres`: `damage = 3.0` (was `4.0`), `fire_rate = 3.6` (was `4.0`)
  - `white_homing_seekers.tres`: `damage = 0.95` (was `1.2`), `fire_rate = 5.8` (was `6.5`)
  - `red_fan_shotgun.tres`: `damage = 0.48` (was `0.55`), `fire_rate = 4.8` (was `5.5`)
- **Upgrades (`resources/upgrades/*.tres`):**
  - `firepower.tres`: `value_per_level = 0.14`, `description = "+14% projectile damage per level."`
  - `fire_rate.tres`: `value_per_level = 0.1`, `description = "+10% fire rate per level."`
- **Enemies & Bosses (`resources/enemies/*.tres`):**
  - `drone_straight.tres`: `max_hp = 3.5`
  - `weaver_sine.tres`: `max_hp = 6.5`
  - `turret_shooter.tres`: `max_hp = 9.0`, `fire_interval = 1.9`, `projectile_speed = 240.0`
  - `bull_charger.tres`: `max_hp = 14.0`, `charge_speed = 660.0`
  - `cow_bomber.tres`: `max_hp = 12.0`, `mine_drop_interval = 1.75`
  - `cow_sniper.tres`: `max_hp = 10.0`, `fire_interval = 1.25`
  - `boss_sentinel.tres`: `max_hp = 135.0`, `fire_interval = 2.8`, `projectile_speed = 350.0`
  - `boss_milk_carrier.tres`: `max_hp = 220.0`, `fire_interval = 2.25`, `projectile_speed = 365.0`
- **Nova Milk-Bomb (`scenes/spells/nova_bomb.gd`):**
  - Update `ENEMY_DAMAGE = 10.0` (was `6.0`) and `BOSS_DAMAGE = 20.0` (was `12.0`) so spells remain high-impact against beefier enemies.

## Acceptance Criteria & Reporting
- All GDScript strictly typed, zero warnings, valid `.tres` formatting preserving existing `uid`s/resource headers.
- Run `git status -s` and `git diff --stat` and confirm ONLY the authorized files above were modified. Report exact modified files.
