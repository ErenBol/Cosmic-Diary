# Pass 5.4 Plan — Pilot Milestones (Claimable Rewards) & Unlockable Starfighter Hangar

Goal: Give players compelling short-, mid-, and long-term retention goals with a tactile reward claim loop and meaningful unlockable gameplay variety.

## Core Loop Added
Play levels & earn combos/stars → **Pilot Medals unlock live** (animated HUD toast) → Pulsing notification badge appears on **Hangar** → **CLAIM** coin & spell awards → **UNLOCK & EQUIP** 1 of 4 illustrated starfighters (via Coins **or** Star Milestones) that changes your ship art on the Main Menu and in combat and grants distinct gameplay perks.

## Execution Order

### Wave A1 — Ship PNGs & Medal Icon (`[AGY]`, Disjoint with A2)
- **Simple Flat UI Icon (SVG):** `assets/sprites/ui/icon_medal.svg` (`32×32`, gold ribbon medal with `#16192C` outline).
- **3 New Playable Starfighters (PNG via Nano Banana, facing RIGHT `→`, `256×256`, verified transparent alpha & tight crop):**
  - `assets/sprites/characters/ship_interceptor.png` — Sleek teal/cream twin-fin speedster.
  - `assets/sprites/characters/ship_tanker.png` — Heavy brass/steel armored dairy cruiser.
  - `assets/sprites/characters/ship_valkyrie.png` — Elite obsidian-plum, gold & coral ace starfighter.

### Wave A2 — Ships, Achievements, Persistence & Perks (`[CODEX]`)
Handoff: `docs/handoffs/pass_5_4_a2_ships_achievements.md`
- **Data Resources:**
  - `resources/ship_data.gd` + 4 ships under `resources/ships/`:
    1. `ship_starter.tres` (`Dairy Shuttle`, Free starter, balanced)
    2. `ship_interceptor.tres` (`Cream Interceptor`, `120 Coins` or `6 Stars` — `+18% Fire Rate`, `+15% Drag Agility`, `-1 Max HP`)
    3. `ship_tanker.tres` (`Butter Dreadnought`, `180 Coins` or `10 Stars` — `+2 Max HP`, `+30px Magnet`, starts with Shield, `-8% Fire Rate`)
    4. `ship_valkyrie.tres` (`Nova Valkyrie`, `260 Coins` or `14 Stars` — `+15% Damage`, `+10% Score`, starts run with `+1` free Nova Bomb if below max)
  - `resources/achievement_data.gd` + 10 Pilot Milestones under `resources/achievements/`:
    1. `first_milk_run` — Clear Level 1 (`+30 Coins`)
    2. `sharpshooter` — Reach an `8×` kill combo (`+40 Coins`)
    3. `untouchable_ace` — Clear any level with 0 HP damage (`+60 Coins` + `1 Nova Bomb`)
    4. `meteor_crusher` — Destroy 10 meteors (`+45 Coins`)
    5. `mine_sweeper` — Destroy 8 Milk Mines (`+45 Coins`)
    6. `spellcaster` — Cast 5 active spells (`+50 Coins` + `1 EMP Zap`)
    7. `cruiser_buster` — Defeat Boss 1 (`+75 Coins`)
    8. `carrier_admiral` — Defeat Boss 2 (`+120 Coins`)
    9. `star_collector` — Earn 9 total stars (`+80 Coins` + `1 Orbital Wingman`)
    10. `galactic_legend` — Earn 15 total stars (`+150 Coins`)
- **EventBus & GameState Persistence (`autoloads/event_bus.gd`, `autoloads/game_state.gd`):**
  - Backward-compatible persistence for `career_stats`, `unlocked_achievements`, `claimed_achievements`, `unlocked_ships`, and `equipped_ship_id` (save-before-commit on claims/unlocks/equips; `F9` resets progression/medals/ships cleanly while preserving settings).
  - Automatic milestone evaluation on `enemy_killed`, `meteor_destroyed`, `mine_popped`, `spell_cast`, `run_summary_ready`, emitting `EventBus.achievement_unlocked(data)` for live HUD toasts!
  - Helpers: `get_equipped_ship()`, `is_ship_unlocked()`, `can_unlock_ship_by_stars()`, `unlock_ship()`, `equip_ship()`, `get_achievement_progress()`, `is_achievement_unlocked()`, `is_achievement_claimed()`, `get_unclaimed_achievement_count()`, `claim_achievement()`.
- **Gameplay Perk Wiring (`scenes/player/player.gd`, `scenes/main/score_tracker.gd`):**
  - `Player` swaps sprite texture to equipped `ShipData.sprite_texture` and applies HP, fire rate, damage, magnet, drag agility, starting shield, and starting free Nova Bomb perks.
  - `ScoreTracker` multiplies awarded kill scores by `GameState.get_equipped_ship().score_mult`.

### Wave B — Hangar & Medals Modal, Badges & Live Toast (`[AGY]`, After Wave A `--import`)
- **Hangar & Medals Overlay (`scenes/ui/hangar_overlay.tscn/.gd`):**
  - 2 top tabs (`SHIPS` | `MEDALS`), `focus_mode = FOCUS_NONE`, safe-area aware, Android Back close.
  - `SHIPS` tab: 2×2 ship cards (fits `720px` cleanly with zero scroll) showing illustrated sprite, stats/perks, Star-Milestone or Coin unlock option, and `EQUIP` / `EQUIPPED` state.
  - `MEDALS` tab: compact list of all 10 milestones sorted with claimable medals on top, live progress bars, reward tags, and glowing `CLAIM` buttons!
- **Menu & Level Select Integration (`main_menu.tscn/.gd`, `level_select.tscn/.gd`):**
  - Add `Hangar` button with live unclaimed-medal count badge on Main Menu & Level Select; update Main Menu `PlayerPreview` sprite live when equipping a new ship!
- **Live Achievement Toast (`hud.tscn/.gd`):**
  - Non-blocking gold/teal slide-in toast in `HUD` when `EventBus.achievement_unlocked` fires mid-run or on clear (plays `powerup` SFX).

### Wave C — Verification, Codex Audit & Changelog (`[AGY]` + read-only `[CODEX]`)
- Run all Godot 4.8 headless gates (`--import --quit`, `level_select.tscn`, `main.tscn`, `main_menu.tscn`), run read-only Codex diff audit, fix any findings, update `docs/changelog.md` + walkthrough, and present a concise summary, manual test checklist, and ready-to-run commit command.
