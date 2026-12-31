# Pass 7.2 Implementation Plan — Gated 30-Level Progression, 6 Ships, 6 Spells (3-Slot Loadout), 8 Upgrades & Sectors 5–6 (Levels 13–18)

## Goal Description
Scale Cosmic Dairy's meta-progression and content for a 30+ level campaign horizon without crowding mobile screens:
1. **Level-Gated Unlocks (30+ Level Pace):** Add `required_level_clear: int` across `ShipData`, `SpellData`, and `UpgradeData` so ships, spells, and advanced upgrades unlock gradually as the player conquers bosses (rather than all at once on Level 1 or cramped into Levels 2–3). Returning saves retain anything already owned.
2. **6 Starfighters, 6 Active Spells (with 3-Slot Mobile Loadout) & 8 Upgrades:**
   - Expand Ships `4 → 6`, Spells `3 → 6`, and Upgrades `5 → 8`.
   - Keep the combat HUD cleanly at **3 touch spell buttons** by letting players swap their **3-slot Equipped Spell Loadout** anytime inside **Shop → Spells** (no annoying pre-game popups).
3. **Sectors 5 & 6 (Levels 13–18):**
   - Add 6 new campaign levels (`level_13.tres`–`level_18.tres`), 2 distinct sector themes (**The Caramel Forge** & **The Astral Yogurt Rift**), 3 new Space-Cow enemy archetypes with fresh mechanics, 2 new multi-phase Bosses, 6 new planet PNGs, and 4 new Pilot Milestones (total `18` medals, `54` max campaign stars).
   - Maintain a strict, logical **1–100 Difficulty Rating** across Levels 1–18 recorded in `docs/DIFFICULTY_AUDIT.md`.

---

## 30-Level Paced Unlock Schedule

### Ships (6 Total — Leaving Room for Ships 7–8 in Future Levels 21–27)
| # | Ship | Unlocks to Buy | Cost / Free Stars | Core Identity |
|---|---|---|---|---|
| 1 | Dairy Shuttle | Starter (L1) | Free | Balanced starter |
| 2 | Cream Interceptor | After **L3** (Boss 1) | 120 / 9 ★ | Rapid fire & agility (`-1 HP`) |
| 3 | Butter Dreadnought | After **L6** (Boss 2) | 200 / 18 ★ | Heavy tank (`+2 HP`, starts with Shield) |
| 4 | Nova Valkyrie | After **L9** (Boss 3) | 300 / 27 ★ | Heavy offense (`+15%` dmg, free Nova Bomb) |
| 5 | **Caramel Striker** *(New)* | After **L12** (Boss 4) | 420 / 36 ★ | Energy specialist (`+30%` faster Energy Bar, `+10%` crit) |
| 6 | **Astral Sovereign** *(New)* | After **L15** (Boss 5) | 560 / 45 ★ | Spell/Score ace (`-20%` spell cooldowns, `+1 HP`, `+10%` score) |

### Spells (6 Total — Unlocked Every 3 Levels; Equip Any 3 in Shop → Spells)
| # | Spell | Unlocks | Cost / Cooldown | Combat Effect |
|---|---|---|---|---|
| 1 | Nova Milk-Bomb | **L1** | 35 / 1.5s | Heavy AoE shockwave + clears bullets |
| 2 | EMP Chain-Zap | After **L3** | 30 / 2.0s | Screen-wide stun + boss delay |
| 3 | Orbital Wingman | After **L6** | 40 / 3.0s | Stackable (up to 3) homing drone companions |
| 4 | **Mirror Aegis** *(New)* | After **L9** | 45 / 2.5s | `4.0 s` reflective barrier dome absorbing bullets & firing counter-bolts back |
| 5 | **Cream Vortex** *(New)* | After **L12** | 50 / 3.0s | `3.5 s` cosmic gravity well pulling nearby enemies, erasing bullets & ticking AoE damage |
| 6 | **Hyper Milk Beam** *(New)* | After **L15** | 55 / 3.5s | `2.4 s` wide continuous piercing player laser sweeping the entire lane |

*Enemy rare spell drops only roll from **unlocked** spells; HUD SpellBar dynamically renders the player's 3 equipped spells.*

### Upgrades (8 Total — Scrollable in Shop → Upgrades)
| # | Upgrade | Unlocks | Effect per Level (Max Lv.5) |
|---|---|---|---|
| 1–5 | Max HP, Firepower, Fire Rate, Coin Magnet, Power-Up Duration | **L1** | Existing core upgrades |
| 6 | **Energy Core** *(New)* | After **L6** | `+15%` faster Energy Bar fill rate (`40 + 25×Lv`) |
| 7 | **Lucky Crit** *(New)* | After **L9** | `+8%` chance for `2×` golden critical hits (`50 + 30×Lv`) |
| 8 | **Spell Mastery** *(New)* | After **L12** | `-10%` spell cooldown (`+1` max charge capacity at Lv.3 & Lv.5) (`60 + 35×Lv`) |

---

## Sectors 5 & 6 — Levels 13–18 Design & Target Difficulty (1–100)

### Sector 5 — "The Caramel Forge" (Levels 13–15, `#241412` + `caramel_embers.svg`)
- **New Enemy #1 — Caramel Mortar (`cow_mortar.tres`, `enemy_cow_mortar.png`):** Hovers right side, launches a glowing caramel mortar bomb toward a telegraphed ground/lane target ring (`0.75 s` warning) that bursts into a 5-way spread (EMP cancels).
- **New Enemy #2 — Forge Striker (`cow_link.tres`, `enemy_cow_link.png`):** Armored striker firing a quick aimed twin-burst before surging forward and looping cleanly.
- **Boss 5 — Caramel Forge Overlord (`boss_caramel_overlord.tres`, `boss_caramel_overlord.png`, `520 HP`):** Alternates 3-ring telegraphed mortar barrages, wide molten beam sweep, and summoning capped `cow_mortar` / `bull_charger` escorts.
- **Target Difficulty:** **L13 (`~66/100`)** → **L14 (`~72/100`)** → **L15 Boss 5 (`~82/100`)**.

### Sector 6 — "The Astral Yogurt Rift" (Levels 16–18, `#140F29` + `astral_vortex.svg`)
- **New Enemy #3 — Astral Phaser (`cow_phaser.tres`, `enemy_cow_phaser.png`):** Telegraphs a bright violet warp shimmer at a new Y-lane (`0.65 s`), blinks into that lane, and fires a tight 3-bolt astral fan (EMP interrupts warp).
- **Boss 6 — Astral Milk-Empress (`boss_astral_empress.tres`, `boss_astral_empress.png`, `620 HP`):** Warps cleanly between top/mid/bottom lanes (`0.7 s` telegraph), fires spiral starlight rings, dual astral rails, and deploys capped `cow_phaser` escorts.
- **Target Difficulty:** **L16 (`~75/100`)** → **L17 (`~81/100`)** → **L18 Boss 6 (`~89/100`)** *(leaving `90–100` for future Levels 19–30)*.

### New Milestones (4 New Medals → 18 Total, 54 Max Stars)
- `overlord_breaker`: Defeat the Caramel Forge Overlord (`+400` coins + `1 Mirror Aegis`)
- `empress_vanquisher`: Defeat the Astral Milk-Empress (`+500` coins + `1 Hyper Milk Beam`)
- `astral_collector`: Earn `45` total campaign stars (`+450` coins)
- `arsenal_master`: Cast `30` total spells (`+250` coins + `1 Cream Vortex`)

---

## Execution Waves (AGY Lead + Codex CLI Worker)
- **Wave A (Visual & Audio Assets):** Generate 13 transparent RGBA PNGs (`ship_caramel_striker`, `ship_astral_sovereign`, `enemy_cow_mortar`, `enemy_cow_link`, `enemy_cow_phaser`, `boss_caramel_overlord`, `boss_astral_empress`, `planet_13`–`18`), 7 flat SVGs (`spell_mirror_aegis`, `spell_cream_vortex`, `spell_hyper_beam`, `bullet_caramel_bomb`, `bullet_astral_bolt`, `caramel_embers`, `astral_vortex`), and 3 synthesized WAV SFX (`spell_aegis`, `spell_vortex`, `spell_beam`); verify `--import --quit`.
- **Wave B (Gated Progression, 6 Ships, 6 Spells + 3-Slot Loadout & 8 Upgrades):** Update data classes, `GameState` backward-compatible gating + `equipped_spells` persistence, 3 new spell scenes, `Player` perks/crit/energy core, `UpgradeShop` scrollable Upgrades + Spells Equip toggle, `HangarOverlay` scrollable 6-ship grid, dynamic 3-slot HUD SpellBar.
- **Wave C (Sectors 5 & 6 — Levels 13–18, 3 Enemies, 2 Bosses, 4 Medals & Endless Integration):** Add Mortar/Striker/Phaser behaviors to `BaseEnemy`, Boss 5/6 cycles to `BossEnemy`, Sectors 5–6 themes to `ScrollingBackground`, `level_13`–`18.tres`, Endless enemy/boss pool expansion, `MeteorSpawner` S5–6 scaling.
- **Wave D (Verification, Audit & Docs):** Run all 4 Godot 4.8 headless gates, Codex CLI read-only diff audit, append Levels 1–18 final verified metrics & 1–100 ratings to `docs/DIFFICULTY_AUDIT.md`, update `docs/changelog.md` & `walkthrough.md`, and commit cleanly.
