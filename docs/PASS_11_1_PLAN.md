# Pass 11.1 Implementation Plan — Sectors 7 & 8 (Levels 19–24), 3 New Enemies, 2 Bosses, 2 Ships, 1 Apex Upgrade & 4 New Medals

## Goal Description
Expand *Cosmic Dairy* from 18 to **24 campaign levels** across 8 distinct cosmic sectors while maintaining a strictly monotonic, formula-verified **1–100 Difficulty Curve** (`docs/DIFFICULTY_AUDIT.md`), extending late-campaign progression locks cleanly across Levels 19–24 (leaving room up to 30+), moving the configurable Campaign Finale Celebration (`triggers_campaign_celebration`) from Level 18 to Level 24, and preserving all Pass 9–10 UI, audio, tutorial, and gameplay guarantees.

---

## 1. New Sectors 7 & 8 — Themes, Enemies & Bosses

### Sector 7 — "The Matcha Monsoon" (Levels 19–21)
- **Visual Theme (`scrolling_background.gd` theme `7`):** Deep emerald-jade storm sky (`#061816` → `#0D2B24` → `#123C2F`), glowing matcha-teal atmospheric ribbon, crisp emerald starlight & drifting storm dust.
- **Enemy #1 — Storm Capacitor Cow (`cow_tesla.tres`, `enemy_cow_tesla.png`, `BehaviorType.TESLA_COIL`):**
  - `21 HP`, `coin_value = 7`, target width `92 px`.
  - Hovers right column (`x ≈ 72–86%`), charges a crackling emerald vertical telegraph (`0.85s`) above and below itself, then fires a **3-way vertical plasma fan** (straight left + upper/lower angled orbs `bullet_tesla_orb.svg`, speed `410 px/s`). EMP stun interrupts charge cleanly.
- **Enemy #2 — Matcha Lancer (`cow_lancer.tres`, `enemy_cow_lancer.png`, `BehaviorType.LANCER_DASH`):**
  - `19 HP`, `coin_value = 7`, target width `90 px`.
  - Approaches to right flank, locks onto player's Y with a crisp lime laser-lance sight (`0.72s`), fires a **2-shot rapid lance burst** (`bullet_tesla_orb.svg`, speed `560 px/s`), then smoothly strafes to a new Y-lane. EMP interrupts lock cleanly.
- **Boss 7 — Matcha Tempest Matriarch (`boss_matcha_matriarch.tres`, `boss_matcha_matriarch.png`, `BossArchetype.TEMPEST_MATRIARCH`, `700 HP`):**
  - Towering emerald-and-gold storm cruiser piloted by a crowned Matcha Matriarch Cow.
  - Attack Cycle: alternates (1) **Twin-Spiral Emerald Storm Volley**, (2) **Telegraphed Dual Corridor Rails** (upper + lower rails leaving a fair middle dodge lane), (3) **Pressurized Storm Milk Beam**, and (4) **Escort Deploy** (capped `<= 3` live `cow_tesla` / `cow_lancer` minions). Phase 2 (`<50% HP`) speeds cycles `1.28×`.

### Sector 8 — "The Obsidian Milk-Core" (Levels 22–24)
- **Visual Theme (`scrolling_background.gd` theme `8`):** Deep obsidian-plum core sky (`#120616` → `#200B24` → `#2E1028`), molten crimson-gold atmospheric rift ribbon, crisp warm starlight & core sparks.
- **Enemy #3 — Void Prism Cow (`cow_prism.tres`, `enemy_cow_prism.png`, `BehaviorType.VOID_PRISM`):**
  - `24 HP`, `coin_value = 8`, target width `96 px`.
  - Hovers cleanly (`x ≈ 74–88%`), charges a crimson-gold prism halo (`0.85s`), then emits a **6-way geometric crystal ring** (`bullet_void_shard.svg`, speed `330 px/s`) with alternating rotation offset each volley. EMP cancels charge cleanly.
- **Boss 8 — Obsidian Milk-Titan (`boss_obsidian_titan.tres`, `boss_obsidian_titan.png`, `BossArchetype.OBSIDIAN_TITAN`, `760 HP`):**
  - Colossal obsidian-and-gold dreadnought powered by a swirling crimson-gold cosmic milk core.
  - Attack Cycle: alternates (1) **Rotating 8-Way Crystal Core Ring**, (2) **Telegraphed Warp-Shift + Dual Obsidian Rails**, (3) **Twin Mortar/Mine Barrage**, (4) **Obsidian Core Beam**, and (5) **Escort Deploy** (capped `<= 3` live `cow_prism` / `cow_phaser` minions). Phase 2 (`<50% HP`) speeds cycles `1.30×`.
- **Campaign Finale Flag:** Set `triggers_campaign_celebration = false` on `level_18.tres` and `triggers_campaign_celebration = true` on `level_24.tres`.

---

## 2. Quantitative Difficulty Curve (Levels 19–24, Same 1–100 Formula)
Using `docs/DIFFICULTY_AUDIT.md`'s exact formula (`MeteorHazardScore = 21` for S7 [L19–21], `23` for S8 [L22–24]):

| Lvl | Name | Sector | Waves | Enemies | Shooters | Elites | Total HP | Boss (HP) | Target Diff (1–100) | Gate Unlocks |
|---:|---|---|---:|---:|---:|---:|---:|---|---:|---|
| 18 | Astral Empress *(existing)* | S6 | 4+B | 39 | 39 | 0 | 1,265 | Empress (620) | **89** | Unlocks: **Matcha Tempest** ship, **Super Amplifier** upgrade |
| 19 | **Jade Squall** | S7 | 5 | 56 | 56 | 2 | ~1,045 | — | **76** | Introduces Storm Capacitor & Matcha Lancer |
| 20 | **Monsoon Conduit** | S7 | 5 | 62 | 62 | 2 | ~1,235 | — | **84** | Escalated S7 squadrons |
| 21 | **Tempest Matriarch** | S7 | 4+B | 36 | 36 | 0 | ~1,350 | Matriarch (700) | **94** | Unlocks: **Obsidian Monarch** ship |
| 22 | **Core Breach** | S8 | 5 | 56 | 56 | 2 | ~1,170 | — | **82** | Introduces Void Prism Cow |
| 23 | **Singularity Vault** | S8 | 5 | 62 | 62 | 2 | ~1,360 | — | **90** | Apex S8 endurance |
| 24 | **Obsidian Titan** | S8 | 4+B | 34 | 34 | 0 | ~1,380 | Titan (760) | **98** | Campaign Finale Celebration (`triggers_campaign_celebration = true`) |

**Strict Monotonic Verification:**
- **Sector Openers:** `6 < 40 < 49 < 59 < 65 < 70 < 76 < 82`
- **Mid-Sector Levels:** `17 < 45 < 60 < 65 < 72 < 78 < 84 < 90`
- **Boss Levels:** `29 < 61 < 65 < 75 < 83 < 89 < 94 < 98`

---

## 3. Progression Locks, New Ships, Upgrade & 4 New Medals (22 Total, 72 ★)
All existing unlocks (L1–L15) stay 100% backward-compatible (no returning player loses access to anything):
- **2 New Starfighters (Total `8` Ships):**
  - `ship_matcha_tempest.tres` (**Matcha Tempest**): Unlocks after **L18**, `720` coins or `54 ★` free (`+1 HP`, `+15%` fire rate, `+18%` crit, `+15%` agility, **Free Cream Vortex**).
  - `ship_obsidian_monarch.tres` (**Obsidian Monarch**): Unlocks after **L21**, `900` coins or `63 ★` free (`+2 HP`, `+22%` damage, `+25%` energy gain, `-25%` spell CD, **Start Shield + Free Hyper Beam**).
- **1 New Apex Upgrade (Total `9` Upgrades):**
  - `overdrive_amp.tres` (**Super Amplifier**): Unlocks after **L18**, Max Lv.5, `75 + 45×Lv` coins → `+0.8s` Super Overdrive duration per level (up to `+4.0s`) and `+5%` Overdrive bonus damage per level (`GameState.get_overdrive_duration_bonus()` & `GameState.get_overdrive_damage_mult()`).
- **4 New Individually Distinct Medals (Total `22` Medals, `72 ★` Max Stars):**
  - `matriarch_tamer` (`BOSS_SEVEN_DEFEATED`): Defeat Boss 7 (`+600` coins + `1 Cream Vortex`) → Boss Bounty Crest using `boss_matcha_matriarch.png` + Emerald `S7` ribbon.
  - `titan_breaker` (`BOSS_EIGHT_DEFEATED`): Defeat Boss 8 (`+750` coins + `1 Hyper Beam`) → Boss Bounty Crest using `boss_obsidian_titan.png` + Obsidian-Gold `S8` ribbon.
  - `nebula_sovereign` (`TOTAL_STARS`, `60 ★`): Earn 60 stars (`+600` coins) → bespoke `medal_star_5.svg` (Sapphire-Gold Tier V).
  - `galactic_perfection` (`TOTAL_STARS`, `70 ★`): Earn 70 stars (`+800` coins + `1 Mirror Aegis`) → bespoke `medal_star_6.svg` (Radiant Diamond Crown Tier VI).

---

## 4. Asset Generation Plan (AGY)
- **13 Transparent RGBA PNGs via `image-generator` (Nano Banana), trimmed & alpha-verified:**
  - Ships (facing RIGHT): `ship_matcha_tempest.png`, `ship_obsidian_monarch.png`
  - Enemies (facing LEFT): `enemy_cow_tesla.png`, `enemy_cow_lancer.png`, `enemy_cow_prism.png`
  - Bosses (facing LEFT): `boss_matcha_matriarch.png`, `boss_obsidian_titan.png`
  - Planets: `planet_19.png` through `planet_24.png`
- **4 Crisp Hand-Coded SVGs:**
  - Projectiles: `bullet_tesla_orb.svg`, `bullet_void_shard.svg`
  - Medals: `medal_star_5.svg`, `medal_star_6.svg`

---

## 5. Execution Waves (AGY + Codex CLI)
1. **Codex Plan Critique (Now):** Read-only review of this plan against codebase architecture, save compatibility, Endless Mode, and difficulty math.
2. **Wave A (AGY Assets):** Generate & alpha-clean all 13 PNGs + 4 SVGs; run `Godot --headless --path . --import --quit`.
3. **Wave B (Codex Worker — Data & Core Mechanics):** Delegate cleanly via `docs/handoffs/pass_11_1_sector_7_8.md` to add `BehaviorType` / `BossArchetype` / `MetricType` enums, `BaseEnemy` (`TESLA_COIL`, `LANCER_DASH`, `VOID_PRISM`), `BossEnemy` (`TEMPEST_MATRIARCH`, `OBSIDIAN_TITAN`), `ScrollingBackground` themes 7 & 8, `MeteorSpawner` S7–8 scaling, `WaveSpawner` Endless Mode 8-sector & 8-boss rotation, `GameState` registrations (Levels 19–24, Ships 7–8, Upgrade 9, Medals 19–22, `overdrive_amp` getters, Boss 7–8 career stats), `Player` Overdrive Amp hook & new ship free-spell support (`cream_vortex`, `hyper_beam`), and all `.tres` files (`cow_tesla`, `cow_lancer`, `cow_prism`, `boss_matcha_matriarch`, `boss_obsidian_titan`, `ship_matcha_tempest`, `ship_obsidian_monarch`, `overdrive_amp`, `level_19`–`24`, `level_18` finale toggle, 4 new achievement `.tres`).
4. **Wave C (AGY UI & Integration):** Wire Boss 7/8 Bounty Crests and `medal_star_5/6.svg` + `FREE VORTEX`/`FREE BEAM` perk tags in `hangar_overlay.gd`, verify `level_select.gd` scrolls smoothly across all 24 planets, verify `F10` boss-jump cycles Bosses 1–8 cleanly, verify `tutorial_overlay` / `hud` / `audio_manager` integration.
5. **Wave D (Verification, Audits & Docs):** Run Godot 4.8 headless verification on all 10 scenes, run Codex CLI read-only diff audit, verify exact difficulty numbers programmatically & update `docs/DIFFICULTY_AUDIT.md`, `docs/changelog.md`, and `walkthrough.md`, then commit & push to `origin/master`.
