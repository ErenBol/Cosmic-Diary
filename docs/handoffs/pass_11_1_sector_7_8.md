# Codex Worker Handoff — Pass 11.1 (Sectors 7 & 8: Levels 19–24, 3 Enemies, 2 Bosses, 2 Ships, 1 Upgrade, 4 Medals)

## Rules
- Engine: **Godot 4.8**, strictly typed GDScript, zero warnings, zero ObjectDB leaks.
- All world entities must use `TimeManager.get_world_delta(delta)`. Communicate across systems via `EventBus`.
- **Append-only enums:** NEVER reorder or insert into existing enums (`BehaviorType`, `BossArchetype`, `MetricType`); ALWAYS append new members at the end so existing `.tres` integer serialization stays 100% intact.
- Do NOT edit `.tscn` UI layouts, `scenes/ui/hangar_overlay.gd`, `assets/`, or `docs/changelog.md` (AGY handles UI integration, assets, Godot headless verification, and docs).
- Do NOT run `git commit` or `git push`.

## Allowed Files to Create / Edit
### Scripts to Modify
1. `resources/enemy_data.gd` — Append `TESLA_COIL`, `LANCER_DASH`, `VOID_PRISM` to `enum BehaviorType` (indices 10, 11, 12).
2. `resources/boss_data.gd` — Append `TEMPEST_MATRIARCH`, `OBSIDIAN_TITAN` to `enum BossArchetype` (indices 6, 7).
3. `resources/achievement_data.gd` — Append `BOSS_SEVEN_DEFEATED`, `BOSS_EIGHT_DEFEATED` to `enum MetricType` (indices 14, 15).
4. `autoloads/game_state.gd`:
   - Add `level_19.tres`–`level_24.tres` to `LEVELS` (24 total).
   - Add `ship_matcha_tempest.tres` & `ship_obsidian_monarch.tres` to `SHIP_DEFINITIONS` (8 total).
   - Add `overdrive_amp.tres` to `UPGRADE_DEFINITIONS` (9 total) and expose:
     - `get_overdrive_duration_bonus() -> float` (`float(get_upgrade_level("overdrive_amp")) * 0.8`)
     - `get_overdrive_damage_mult() -> float` (`1.35 + float(get_upgrade_level("overdrive_amp")) * 0.05`)
   - Add `matriarch_tamer.tres`, `titan_breaker.tres`, `nebula_sovereign.tres`, `galactic_perfection.tres` to `ACHIEVEMENT_DEFINITIONS` (22 total).
   - Add `"boss_seven_defeated": 0` and `"boss_eight_defeated": 0` to `DEFAULT_CAREER_STATS`.
   - **CRITICAL BACKWARD COMPATIBILITY:** In `load_game()` / `_validate_career_stats()`, default any missing keys from `DEFAULT_CAREER_STATS` to `0` when loading an older save that already has a `career_stats` dictionary (still reject invalid/non-numeric present values!).
   - Wire Boss 7 (level 21) & Boss 8 (level 24) defeat tracking into `career_stats`, `get_achievement_progress()`, and `debug_unlock_all()` (`F3`).
5. `scenes/enemies/base_enemy.gd`:
   - Implement `BehaviorType.TESLA_COIL`: hovers in hold column (`_uses_hold_column()`), charges vertical crackling emerald telegraph (`enemy_data.telegraph_duration`), fires 3-way vertical fan (`-28°`, `0°`, `+28°`) using `enemy_data.projectile_texture`, EMP stun cancels telegraph cleanly.
   - Implement `BehaviorType.LANCER_DASH`: hovers in hold column, tracks player Y briefly (`track_duration`), locks lime laser sight (`telegraph_duration`), fires rapid 2-shot aimed lance burst (`0.14s` apart or dual vertical-offset bolts), then glides to a new Y lane; EMP cancels cleanly.
   - Implement `BehaviorType.VOID_PRISM`: hovers in hold column, charges crimson-gold hexagonal/circular prism halo (`telegraph_duration`), emits 6-way radial crystal ring (`enemy_data.projectile_texture`) alternating `+30°` phase each shot; EMP cancels cleanly.
   - Draw crisp, readable telegraphs for all 3 in `_draw()` using world delta timers.
6. `scenes/enemies/boss_enemy.gd`:
   - Implement `BossArchetype.TEMPEST_MATRIARCH` (Boss 7): alternates (0) twin-spiral emerald storm volley, (1) telegraphed dual corridor rails (`RAIL_WARNING` with safe dodge gap), (2) pressurized storm milk beam (`BEAM_WARNING`), (3) deploying capped `<= 3` live `minion_data` escorts. Phase 2 (`<50% HP`) applies `phase_two_speed_multiplier`.
   - Implement `BossArchetype.OBSIDIAN_TITAN` (Boss 8): alternates (0) rotating 8-way crystal core ring, (1) telegraphed warp reposition (`WARP_WARNING`) + dual rail shot, (2) drifting milk-mine/mortar salvo (`fires_mine_salvo`), (3) obsidian core beam (`BEAM_WARNING`), (4) deploying capped `<= 3` live `minion_data` escorts. Phase 2 (`<50% HP`) applies `phase_two_speed_multiplier`.
7. `scenes/main/scrolling_background.gd`:
   - Add Sector 7 ("The Matcha Monsoon": deep emerald-jade `#061816` → `#0D2B24` → `#123C2F`, emerald ribbon) and Sector 8 ("The Obsidian Milk-Core": deep obsidian-plum `#120616` → `#200B24` → `#2E1028`, crimson-gold ribbon) to `SECTOR_THEMES`.
   - Update theme clamping from `1..6` to `1..8` and Endless modulo from `% 6` to `% 8`.
8. `scenes/hazards/meteor_spawner.gd`:
   - Add Sector 7 (`level_number >= 19`) and Sector 8 (`level_number >= 22`) meteor cadence/speed bands (incrementally brisker than L16–18 while remaining fair on mobile).
9. `scenes/enemies/wave_spawner.gd`:
   - Add `ENDLESS_ENEMIES_TIER5` (`cow_tesla.tres`, `cow_lancer.tres`, `cow_prism.tres`) and append `boss_matcha_matriarch.tres` & `boss_obsidian_titan.tres` to `ENDLESS_BOSSES`; wire Endless sector progression cleanly across all 8 sectors.
10. `scenes/main/main.gd`:
    - Update Endless meteor level clamp from `mini(GameState.endless_sector * 3, 18)` to `mini(GameState.endless_sector * 3, 24)`.
11. `scenes/player/player.gd`:
    - In `trigger_energy_overdrive()`, use `var overdrive_duration: float = OVERDRIVE_DURATION + GameState.get_overdrive_duration_bonus()` for both `_overdrive_remaining` and `EventBus.overdrive_activated.emit(overdrive_duration)`.
    - In bullet damage calculation, use `GameState.get_overdrive_damage_mult()` instead of hardcoded `1.35` when `overdrive_active`.

### Resources (`.tres`) to Create / Modify
All texture paths already exist on disk:
- Enemies (`resources/enemies/`):
  - `cow_tesla.tres` (`id="cow_tesla"`, `max_hp=21.0`, `behavior_type=10`, `coin_value=7`, `target_width=92.0`, `sprite_texture="res://assets/sprites/characters/enemy_cow_tesla.png"`, `projectile_texture="res://assets/sprites/projectiles/bullet_tesla_orb.svg"`, `projectile_speed=410.0`, `fire_interval=2.15`, `telegraph_duration=0.85`, `hold_x_min=0.72`, `hold_x_max=0.86`, `color=Color("#10B981")`)
  - `cow_lancer.tres` (`id="cow_lancer"`, `max_hp=19.0`, `behavior_type=11`, `coin_value=7`, `target_width=90.0`, `sprite_texture="res://assets/sprites/characters/enemy_cow_lancer.png"`, `projectile_texture="res://assets/sprites/projectiles/bullet_tesla_orb.svg"`, `projectile_speed=560.0`, `fire_interval=2.0`, `track_duration=0.55`, `telegraph_duration=0.72`, `hold_x_min=0.74`, `hold_x_max=0.88`, `color=Color("#2EC4B6")`)
  - `cow_prism.tres` (`id="cow_prism"`, `max_hp=24.0`, `behavior_type=12`, `coin_value=8`, `target_width=96.0`, `sprite_texture="res://assets/sprites/characters/enemy_cow_prism.png"`, `projectile_texture="res://assets/sprites/projectiles/bullet_void_shard.svg"`, `projectile_speed=330.0`, `fire_interval=2.35`, `telegraph_duration=0.85`, `hold_x_min=0.74`, `hold_x_max=0.88`, `color=Color("#FF5C77")`)
  - `boss_matcha_matriarch.tres` (`id="boss_matcha_matriarch"`, `display_name="TEMPEST MATRIARCH"`, `boss_archetype=6`, `max_hp=700.0`, `target_width=310.0`, `sprite_texture="res://assets/sprites/characters/boss_matcha_matriarch.png"`, `projectile_texture="res://assets/sprites/projectiles/bullet_tesla_orb.svg"`, `spawns_minions=true`, `minion_data=cow_tesla.tres`, `max_active_minions=3`, `phase_two_speed_multiplier=1.28`)
  - `boss_obsidian_titan.tres` (`id="boss_obsidian_titan"`, `display_name="OBSIDIAN MILK-TITAN"`, `boss_archetype=7`, `max_hp=760.0`, `target_width=320.0`, `sprite_texture="res://assets/sprites/characters/boss_obsidian_titan.png"`, `projectile_texture="res://assets/sprites/projectiles/bullet_void_shard.svg"`, `spawns_minions=true`, `fires_mine_salvo=true`, `minion_data=cow_prism.tres`, `max_active_minions=3`, `phase_two_speed_multiplier=1.30`)
- Ships (`resources/ships/`):
  - `ship_matcha_tempest.tres`: `ship_id="matcha_tempest"`, `display_name="Matcha Tempest"`, `required_level_clear=18`, `unlock_cost=720`, `unlock_stars=54`, `max_hp_mod=1`, `fire_rate_mult=1.15`, `crit_chance_bonus=0.18`, `drag_agility_mult=1.15`, `starting_free_spell_id="cream_vortex"`, `accent_color=Color("#10B981")`, `sprite_texture="res://assets/sprites/characters/ship_matcha_tempest.png"`
  - `ship_obsidian_monarch.tres`: `ship_id="obsidian_monarch"`, `display_name="Obsidian Monarch"`, `required_level_clear=21`, `unlock_cost=900`, `unlock_stars=63`, `max_hp_mod=2`, `damage_mult=1.22`, `energy_gain_mult=1.25`, `spell_cooldown_mult=0.75`, `starts_with_shield=true`, `starting_free_spell_id="hyper_beam"`, `accent_color=Color("#FF5C77")`, `sprite_texture="res://assets/sprites/characters/ship_obsidian_monarch.png"`
- Upgrade (`resources/upgrades/`):
  - `overdrive_amp.tres`: `id="overdrive_amp"`, `display_name="Super Amplifier"`, `description="+0.8s Super duration and +5% Super damage."`, `max_level=5`, `base_cost=75`, `cost_step=45`, `required_level_clear=18`
- Achievements (`resources/achievements/`):
  - `matriarch_tamer.tres` (`id="matriarch_tamer"`, `display_name="Storm Tamer"`, `description="Defeat Tempest Matriarch on Level 21."`, `metric=14`, `target_value=1`, `reward_coins=600`, `reward_spell_id="cream_vortex"`, `reward_spell_count=1`)
  - `titan_breaker.tres` (`id="titan_breaker"`, `display_name="Titan Breaker"`, `description="Defeat Obsidian Milk-Titan on Level 24."`, `metric=15`, `target_value=1`, `reward_coins=750`, `reward_spell_id="hyper_beam"`, `reward_spell_count=1`)
  - `nebula_sovereign.tres` (`id="nebula_sovereign"`, `display_name="Nebula Sovereign"`, `description="Earn 60 total campaign stars."`, `metric=8`, `target_value=60`, `reward_coins=600`)
  - `galactic_perfection.tres` (`id="galactic_perfection"`, `display_name="Galactic Legend II"`, `description="Earn 70 total campaign stars."`, `metric=8`, `target_value=70`, `reward_coins=800`, `reward_spell_id="mirror_aegis"`, `reward_spell_count=1`)
- Levels (`resources/levels/`):
  - Edit `level_18.tres`: set `triggers_campaign_celebration = false`.
  - Create `level_19.tres` ("JADE SQUALL", S7, `sector_theme=7`, `sector_title="THE MATCHA MONSOON"`, `sector_accent=Color("#10B981")`, `planet_19.png`, 5 waves, 56 enemies, target ~1045 total HP → Diff ~76)
  - Create `level_20.tres` ("MONSOON CONDUIT", S7, `sector_theme=7`, `planet_20.png`, 5 waves, 62 enemies, target ~1235 total HP → Diff ~84)
  - Create `level_21.tres` ("TEMPEST MATRIARCH", S7 Boss, `sector_theme=7`, `planet_21.png`, 4 prelude waves [36 enemies, ~650 HP] + Boss 7 [700 HP] → Diff ~94)
  - Create `level_22.tres` ("CORE BREACH", S8, `sector_theme=8`, `sector_title="THE OBSIDIAN MILK-CORE"`, `sector_accent=Color("#FF5C77")`, `planet_22.png`, 5 waves, 56 enemies, target ~1170 total HP → Diff ~82)
  - Create `level_23.tres` ("SINGULARITY VAULT", S8, `sector_theme=8`, `planet_23.png`, 5 waves, 62 enemies, target ~1360 total HP → Diff ~90)
  - Create `level_24.tres` ("OBSIDIAN TITAN", S8 Boss Finale, `sector_theme=8`, `planet_24.png`, 4 prelude waves [34 enemies, ~620 HP] + Boss 8 [760 HP] → Diff ~98, `triggers_campaign_celebration = true`)

## Acceptance Criteria
- Strict GDScript typing, zero warnings, clean `git status` limited strictly to allowed files.
- Return a concise summary of all modified/created files and any edge cases handled.
