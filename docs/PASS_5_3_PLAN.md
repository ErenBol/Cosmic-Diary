# Pass 5.3 Plan — Balance Fixes, Arcade Scoring/3-Star Planets, Mobile Juice & Settings

Source: On-device Pass 5.2 APK feedback + Option A (Arcade Replayability + Mobile Juice & Settings).
*(Roadmap note: Unlockable Ships / Hangar is planned for Pass 5.4 / Phase 6 after Pass 5.3.)*

## Execution Order

### Wave A — Balance Pass, Bigger Enemies & Faster Meteors (`[CODEX]`)
Handoff: `docs/handoffs/pass_5_3_a1_balance_meteors.md`
- **Faster, Punchier Meteors (`scenes/hazards/meteor_spawner.gd`, `scenes/hazards/meteor.gd`):**
  - Raise meteor travel speed: Levels 2–3 `330–400 px/s` (was `220–265`), Levels 4–6 `420–510 px/s` (was `275–340`).
  - Snappier `0.50s` edge warning telegraph (was `0.60s`), faster spin (`-3.0..3.0 rad/s`), HP `3.0` (rock) / `4.5` (milk block).
- **Bigger, More Readable Enemies (`scenes/enemies/base_enemy.gd`, `boss_enemy.gd`, `wave_spawner.gd`):**
  - Increase `STANDARD_SCALE_MULT` from `1.30` to `1.48` (sprites + collision radii + safe formation spacing).
  - Increase `BOSS_SCALE_MULT` from `1.05` to `1.18` (with fitted collision and hold-X margin).
- **Player vs. Enemy Rebalance (`resources/weapons/*.tres`, `resources/upgrades/firepower.tres`, `fire_rate.tres`, `resources/enemies/*.tres`, `scenes/spells/nova_bomb.gd`):**
  - Trim player base & crate DPS (~18–22% smoother curve so maxed upgrades don't vaporize bosses in 2.5s):
    - `basic_blaster.tres`: `fire_rate 8.0 -> 6.5`
    - `green_hyper_twin.tres`: `fire_rate 14.0 -> 11.5`, `damage 0.65 -> 0.55`
    - `blue_piercing_lance.tres`: `damage 4.0 -> 3.0`, `fire_rate 4.0 -> 3.6`
    - `white_homing_seekers.tres`: `damage 1.2 -> 0.95`, `fire_rate 6.5 -> 5.8`
    - `red_fan_shotgun.tres`: `damage 0.55 -> 0.48`, `fire_rate 5.5 -> 4.8`
    - `firepower.tres`: `value_per_level 0.20 -> 0.14` (+70% max)
    - `fire_rate.tres`: `value_per_level 0.12 -> 0.10` (+50% max)
  - Strengthen enemies & bosses so telegraphs and mechanics shine:
    - `drone_straight`: HP `2 -> 3.5`
    - `weaver_sine`: HP `4 -> 6.5`
    - `turret_shooter`: HP `5 -> 9.0`, `fire_interval 2.2 -> 1.9`, `projectile_speed 210 -> 240`
    - `bull_charger`: HP `8 -> 14.0`, `charge_speed 620 -> 660`
    - `cow_bomber`: HP `6 -> 12.0`, `mine_drop_interval 2.0 -> 1.75`
    - `cow_sniper`: HP `5 -> 10.0`, `fire_interval 1.4 -> 1.25`
    - `boss_sentinel` (Boss 1): HP `72 -> 135.0`, `fire_interval 3.5 -> 2.8`, `projectile_speed 320 -> 350`
    - `boss_milk_carrier` (Boss 2): HP `120 -> 220.0`, `fire_interval 2.6 -> 2.25`, `projectile_speed 335 -> 365`
  - Keep Nova Milk-Bomb impactful against beefier foes (`ENEMY_DAMAGE 6 -> 10`, `BOSS_DAMAGE 12 -> 20`).

### Wave B — Scoring, Combo, 3-Star Persistence, Settings State, Haptics & Callouts (`[CODEX]`)
Handoff: `docs/handoffs/pass_5_3_b1_score_settings_vfx.md`
- **EventBus (`autoloads/event_bus.gd`):**
  - Add `score_changed(score: int, combo: int, multiplier: int)`, `callout_requested(world_position: Vector2, text: String, color: Color)`, `run_summary_ready(summary: Dictionary)`.
- **Persistence & Settings (`autoloads/game_state.gd`, `autoloads/audio_manager.gd`, `scenes/player/player.gd`):**
  - Backward-compatible save fields in `GameState`: `level_stars: Dictionary`, `level_best_scores: Dictionary`, and `settings: Dictionary` (`bgm_volume`, `sfx_volume`, `haptics_enabled`, `drag_sensitivity`, `tutorial_seen`).
  - Helpers: `record_level_result(...)`, `get_level_stars(index)`, `get_total_stars()`, `get_level_best_score(index)`, `set_setting(...)` / typed getters, `save_settings()`. (`F9` resets progression/stars/scores/spells while preserving user audio/haptics/sensitivity settings.)
  - `AudioManager`: apply persisted `bgm_volume` and `sfx_volume` dynamically alongside mute toggle.
  - `Player`: scale relative touch drag by `GameState.get_drag_sensitivity()` (`0.65×–1.65×`) and emit floating callouts for heal, shield, repeat crate bonus, and spell pickups.
- **Run Score & Combo Tracker (`scenes/main/score_tracker.gd` wired in `main.tscn/.gd`):**
  - Tracks live `score`, `combo`, `max_combo`, `multiplier` (`1×`..`5×`), `coins_earned`, and `damage_taken` during a run (`process_mode = 1` so combo decay timer pauses cleanly).
  - Awards score for enemies, bosses, meteors, and mines; resets combo on HP damage; evaluates 1–3 star rating on clear (Star 1: Clear; Star 2: ≥70% HP; Star 3: Max Combo ≥8 or Zero Damage) + small score-to-coin bonus; saves via `GameState` and emits `EventBus.run_summary_ready`.
- **Floating World Callouts & Android Haptics (`scenes/vfx/floating_text.gd`, `scenes/vfx/vfx_manager.gd`):**
  - Crisp floating callout labels (`+10 COINS`, `SHIELD!`, `NOVA +1`, `COMBO x3!`, etc.) that rise, fade, and `queue_free()` cleanly.
  - Subtle Android/iOS haptic pulses (`Input.vibrate_handheld`, gated by `GameState.is_haptics_enabled()` and headless guard) on player hit, EMP, Nova blast, and boss defeat.

### Wave C — UI Overhaul: Settings Modal, Score/Combo HUD, Result Card, 3-Star Planets & Level 1 Hint (`[AGY]`)
- **Flat Settings Icon (`assets/sprites/ui/icon_settings.svg`):** crisp geometric gear SVG matching `ART_DIRECTION.md`.
- **Settings Overlay (`scenes/ui/settings_overlay.tscn/.gd`):** reusable `CanvasLayer` modal with `BGM Volume`, `SFX Volume`, `Drag Sensitivity` sliders, `Haptics On/Off` toggle, `Close` button, safe-area padding, and `focus_mode = FOCUS_NONE`. Wired into both **Main Menu** and **Pause Overlay** (with Android Back closing it cleanly).
- **HUD (`scenes/ui/hud.tscn/.gd`):**
  - Compact live `SCORE` + popping `xN` combo badge in top bar/combat strip.
  - Upgraded **Post-Run Summary Card** (`ResultOverlay`): displays 3 large star icons (on victory/clear), Run Score + `"NEW BEST!"` tag, Max Combo, Coins Earned, and clean action buttons (`Upgrade Shop`, `Next Level` / `Retry`, `Level Select`).
  - Non-blocking **Level 1 First-Run Hint** (`"Drag anywhere to fly  •  Tap spells bottom-right"`) shown once for `4s` when `not GameState.has_seen_tutorial()`.
- **Level Select (`scenes/ui/level_select.gd`):**
  - Replace single cleared star with a crisp **3-star rating row** under/over each planet (`★ ★ ☆` using `icon_star.svg` tinted gold vs muted slate) and show total earned stars (`★ X / 18`) in the top bar.

### Wave D — Verification, Codex Audit & Checkpoint (`[AGY]` + read-only `[CODEX]`)
- Run all Godot 4.8 headless gates (`--import --quit`, `level_select.tscn`, `main.tscn`, `main_menu.tscn`) with exit code `0` and zero warnings/ObjectDB leaks.
- Run read-only Codex diff audit (`codex exec -s read-only ...`).
- Update `docs/changelog.md`, write walkthrough, and present a manual test checklist + ready-to-run commit command.
