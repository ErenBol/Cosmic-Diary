# Pass 6.1 Plan — Sectors 3 & 4 ("The Cheddar Nebula" & "The Frozen Creamery")

## Goals
1. **Future-Proof Non-Final-Level Architecture:** Remove hardcoded 2-sector / 6-level / final-level assumptions across `LevelData`, `GameState`, `LevelSelect`, `HUD`, `UpgradeShop`, `ScrollingBackground`, and `Main` (`F10` dynamic boss cycle). Clearing the highest currently available level shows `SECTOR CLEARED` + `Replay Level` without looping `current_level` back to Level 1.
2. **Sector 3 — "The Cheddar Nebula" (Levels 7–9):** Warm cosmic amber-indigo backdrop (`#221626`) with drifting `cheddar_ring.svg`, introducing **Cheese Splitter** (`cow_splitter.tres`) & **Paladin Shield-Cow** (`cow_paladin.tres`), culminating in **Boss 3: Cheddar Dreadnought** (`boss_cheddar_dreadnought.tres`, `340 HP`).
3. **Sector 4 — "The Frozen Creamery" (Levels 10–12):** Deep glacial navy-teal backdrop (`#0E1C2D`) with drifting `ice_crystals.svg`, introducing **Frost Cryo-Cow** (`cow_cryo.tres`) firing `bullet_frost_shard.svg`, culminating in **Boss 4: Cryo-Cream Sovereign** (`boss_cryo_sovereign.tres`, `430 HP`).
4. **4 New Endgame Milestones:** `dreadnought_crusher` (Boss 3), `sovereign_slayer` (Boss 4), `cosmos_master` (27 Total Stars), and `overdrive_ace` (Clear any level on Hard Mode).

## Task Division (Single-Writer Safe)
- **Wave A1 (`[AGY]`):** Generate 11 Nano Banana PNGs (`enemy_cow_splitter.png`, `enemy_cow_paladin.png`, `enemy_cow_cryo.png`, `boss_cheddar_dreadnought.png`, `boss_cryo_sovereign.png`, `planet_07.png`–`planet_12.png` with verified transparent RGBA & tight crops) + 3 vector SVGs (`bullet_frost_shard.svg`, `cheddar_ring.svg`, `ice_crystals.svg`).
- **Wave A2 (`[CODEX]` — `docs/handoffs/pass_6_1_a2_sectors_3_4.md`):** Extend `LevelData`, `EnemyData`, `BossData`, `AchievementData`, `GameState`, `BaseEnemy`, `BossEnemy`, `ScoreTracker`, `MeteorSpawner`, `ScrollingBackground`, `Main`, update Levels 1–6 metadata, and create all new enemy/boss/level/achievement `.tres` resources (`level_07.tres`–`level_12.tres`).
- **Wave B1 (`[AGY]`):** Update `level_select.gd` (dynamic multi-sector layout from `LevelData`), `hud.gd`, and `upgrade_shop.gd` (non-final-level `SECTOR CLEARED` messaging).
- **Wave C1 (`[AGY]` + `[CODEX]`):** Run all 4 Godot 4.8 headless gates + read-only Codex diff audit + `docs/changelog.md` + commit.
