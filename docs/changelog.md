# Changelog

## 2026-12-27

- Fixed Slice 1's seven EventBus signal warnings and three typed node assignment warnings.
- Added data-driven combat, three waves of 5, 6, and 8 enemies, and a 40-coin pool with magnetic pickup. A 120 px bottom lane stays clear, and the final wave leaves 7.5 s to collect drops.
- Added contact damage with 1 s of invulnerability, an EventBus-driven HUD, and R to restart after either result. Level completion saves the wallet and level progress through GameState.
- Godot 4.8 reproduced all ten warnings. Headless import and gameplay smoke passed with warnings treated as errors. The smoke covered bullet damage, pickup and offscreen recycling, wave progression, saving, and both restart paths.

### Slice 2.5

- Switched wave completion to kills only. Surviving fly-through enemies wrap toward the player's current lane with their HP intact. Level 1 now has 5, 6, and 10 enemies across its three waves, with formation turrets in waves 2 and 3.
- Added a 60-shot enemy pool. Turrets aim slow shots at the player's current position. Each hit deals 1 HP when the player is vulnerable and recycles the shot.
- Added debug-only F9 to overwrite the save with defaults and restart. Failed writes preserve the live state and existing save.
- Godot 4.8 headless passed import, combat, and isolated save checks. A stationary bottom-rail run completed the old level in 45 s and could no longer complete it after the fix.

### Slice 3

- Added four magnetic power-ups with weighted drops and a guaranteed drop from each wave's final kill. The HUD shows buff countdowns, shield state, and weapon tier.
- Added the five-upgrade shop after wins and defeats. Purchases, victories, and defeat wallets are saved. Victory over Sentinel loops to Level 1 with the wallet and upgrades intact.
- Added Levels 2 and 3, Sentinel's two phases and pooled spread and beam attacks, and a 12-coin boss reward. Debug builds use F10 to jump to Level 3 with 100 extra coins. T and F9 keep their existing actions.
- Godot 4.8 headless loaded 58 scripts, scenes, and resources with warnings treated as errors. Gameplay checks measured 12 normal shots and 24 boosted shots in 0.5 s, and 51 warning frames and 36 firing frames for the beam at 60 Hz. The smoke also passed shop purchases, failed-write rollback, progression, and save reset.

## 2026-12-28

- Added persistent level completion/unlock data and the dynamic sector map, main menu, pause overlay, HUD announcement banner, and menu-mode shop entry.
- Added AudioManager with a 10-player SFX pool, looping space BGM, world slow pitch response, event-driven sounds, and a keyboard-safe HUD mute toggle. Connected shot, enemy hit, boss beam, and shop UI sounds.
- Switched audio streams to imported resources, stopped and cleared audio players on exit, skipped playback on headless, and grouped Wave and Audio controls in the HUD's top-right bar.
- Verified Slice 3.5 in Godot 4.8 headless. All 63 scripts, scenes, and resources loaded. All eight waves produced repeatable spawn positions inside their movement bounds.
- Verified pickup-only Time Slow (3 s base, 5.25 s maximum), F9/F10, timed weapon switching and refresh rewards, piercing hit deduplication, homing retargeting, and HUD reversion. Removed the temporary verification project.

- Reduced pickup magnet radius to 72 px with 10 px per upgrade. Enemy and beam contact damage triggers on entry, and each projectile can hit independently.
- Ordinary kills now choose one loot drop. Verified regular coins, rolled and guaranteed power-ups, and the 12-coin boss reward separately in Godot 4.8 headless. Contact tests verified two consecutive hits, continuous overlap, re-entry, and shield absorption.
- Added per-instance enemy hit-flash shaders, the milk-beam and time-slow shaders, player exhaust and recoil, idle enemy and pickup motion, event-driven particle bursts, and camera shake. Existing shader and particle assets are referenced directly.
- Added the delayed level-clear fly-out with boosted vacuum for active coins and pickups, gentle enemy separation, and player-directed lane chasing for drones and weavers.
- Added Pass 4.2 consumable active spells (Nova Milk-Bomb, EMP Chain-Zap, Orbital Wingman): `SpellData` resources and backward-compatible `spell_charges` persistence in `GameState` (resettable with F9), EventBus signals (`spell_charges_changed`, `spell_cast`, `nova_bomb_detonated`), AudioManager SFX (`spell_nova`, `spell_emp`, `spell_wingman`), a Spells (Consumables) section in `UpgradeShop`, rare weighted enemy spell drops (+1 charge or +10 bonus coins when full), combat implementations under `scenes/spells/` with enemy stun / boss attack slow, and a bottom-left 1-tap HUD spell bar with desktop hotkeys `1`/`2`/`3`. Verified with Godot 4.8 headless import and scene checks with exit code 0 and zero errors, warnings, or ObjectDB leaks.
- Added Pass 4.3 Sector 2 ("The Milky Belt", Levels 4–6): extended `EnemyData`, `BossData`, and `LevelData`; added Charging Bull (`bull_charger.tres`, dashed coral telegraph + high-speed charge), Milk Bomber (`cow_bomber.tres`, destructible 2 HP `MilkMine`s under a pausable `Mines` container that burst into 4-way coral spreads if left alive), Sniper Cow (`cow_sniper.tres`, sky-blue to coral laser lock + pooled `bullet_sniper_rail.svg` rail shots), and Boss 2 (`boss_milk_carrier.tres`, "MILK-TANK CARRIER" alternating twin-cannon spreads, drifting mines, and capped hangar-bay `drone_straight` deploys).
- Added Levels 4–6 (`level_04.tres`–`level_06.tres`) in `GameState.LEVELS`, deep plum-indigo (`#17142B`) Sector 2 backdrop + muted drifting `asteroid_belt.svg` layer in `scrolling_background.gd`, a 6-node S-curve layout across `1280×720` in `level_select.gd` highlighting both Level 3 and Level 6 as Boss nodes, HUD Boss HP bar fallback to `"MEGA UDDER-CRUISER"`, and `F10` debug jump targeting Level 3 (toggling to Level 6 when already on Level 3).
- Audio timing note: moved `spell_nova.wav` trigger to `EventBus.spell_cast` in `AudioManager` because the 950 ms sample begins with a 0.28 s launch whistle before the explosion, making immediate cast playback punchier than detonation playback.
- Verified Pass 4.3 in Godot 4.8 headless (`--import --quit`, `level_select.tscn`, and `main.tscn`), all exiting 0 with zero GDScript errors, warnings, or ObjectDB leaks.
- Added Pass 5.1 mobile readiness & Android input polish: configured `display/window/handheld/orientation=4` (`sensor_landscape`), `application/config/quit_on_go_back=false`, and `display/window/stretch/aspect="keep"` (kept clean letterboxing with `canvas_items` because combat hold columns, camera center `(640, 360)`, and boss patrol/hold X coordinates assume fixed `1280×720` geometry so balance stays identical across phones).
- Upgraded `Player` to active-finger multi-touch (`InputEventScreenTouch` + `InputEventScreenDrag` by `event.index` in `_unhandled_input`) so tapping HUD controls never teleports or hijacks steering while keeping desktop mouse/keyboard controls intact; enlarged mobile HUD and Level Select top-bar touch targets to `>= 48px`.
- Added `UISafeArea` (`autoloads/ui_safe_area.gd`) mapping `DisplayServer.get_display_safe_area()` into viewport coordinates on Android/iOS (falling back to default margins on desktop) and wired it on `_ready()` and `size_changed` across `HUD`, `LevelSelect`, `MainMenu`, and `UpgradeShop`.
- Added `NOTIFICATION_WM_GO_BACK_REQUEST` handling across `Main` (closes shop overlay, returns to Level Select from result overlay, or toggles pause during play), `LevelSelect` (closes shop or returns to Main Menu), and `MainMenu` (closes shop or quits from root).
- Updated `.gitignore` to exclude `*.keystore`, `*.jks`, `*.apk`, `*.aab`, and `android/build/` (note: if adding release signing credentials to `export_presets.cfg` later, do not commit keystore passwords). Confirmed `AudioManager` loads all audio via imported `load("res://assets/audio/...")` resources with no raw `FileAccess` calls.
- Verified Pass 5.1 in Godot 4.8 headless (`--import --quit`, `level_select.tscn`, `main.tscn`, and default `main_menu.tscn`), all exiting 0 with zero GDScript errors, warnings, or ObjectDB leaks.

## 2026-12-29

### Pass 5.2 — Mobile Visuals, Fullscreen Scaling, X/Y Drag & Meteor Rain
- Generated Pass 5.2 mobile visual assets (Wave A1): flat UI SVGs (`heart_full.svg`, `heart_empty.svg`, `icon_audio_on.svg`, `icon_audio_off.svg`) and Nano Banana illustrated PNGs (`planet_01.png`–`planet_06.png` at `256×256`, `meteor_rock.png` and `meteor_milk_block.png` at `224×224`) verified with true transparent alpha backgrounds and tight crops.
- Delegated fullscreen `"expand"` scaling, live viewport bounds, X/Y player drag/2D keyboard movement, and mobile enemy scaling (`1.30×` standard enemies, `1.05×` bosses) to Codex CLI (Wave A2 via `docs/handoffs/pass_5_2_a2_scaling_xy.md`): switched `project.godot` to `stretch/aspect="expand"` with `move_left`/`move_right`, updated `UISafeArea` for `"expand"`, centered `Camera2D` dynamically in `main.gd`, and replaced hardcoded `1280×720` combat/background/hold-column limits with `get_viewport_rect().size`.
- Delegated diagonal Dairy Meteor Rain hazard to Codex CLI (Wave B1 via `docs/handoffs/pass_5_2_b1_meteor_rain.md`): added `scenes/hazards/meteor.tscn/.gd` and `meteor_spawner.gd` wired under pausable `Hazards` in `main.tscn/.gd`, disabled in Level 1, light in Levels 2–3, heavier in Levels 4–6, with `0.6s` flashing edge warnings, `TimeManager.get_world_delta(delta)` timing, `2–3 HP` destructible meteors with pop VFX + bonus coin chance, Nova Bomb clearing, and `0.65s` player contact invulnerability frames.
- Overhauled mobile UI (Wave C1): split `UpgradeShop` into `UPGRADES` | `SPELLS` tabs fitting on `720px` with zero scrolling; replaced `LevelSelect` cards with the 6 planet PNGs along a glowing dashed orbital S-curve with touch-anywhere drag scrolling (`14px` tap threshold, inertia, hidden scrollbar); updated `HUD` with heart icons (`>8` numeric fallback), compact `W X/Y` + icon-only `Pause`/`Mute` buttons, and bottom-right `SpellBar`; made `MainMenu` ship preview viewport-responsive.
- Verified Pass 5.2 in Godot 4.8 headless (`--import --quit`, `level_select.tscn`, `main.tscn`, and default `main_menu.tscn`) and a read-only Codex diff audit: all headless checks exited `0` with zero GDScript errors, warnings, or ObjectDB leaks.
