# Campaign Difficulty Audit (Levels 1–24+)

## 1–100 Difficulty Rating Formula (30-Level Horizon)
To keep difficulty ratings objective, consistent, and scalable up to 30+ levels (so Level 12 sits near ~`70–75`, Level 18 near ~`86–90`, Level 24 near ~`98`, and future Levels 25–30+ can scale cleanly):

```text
Difficulty (1–100) = clamp(round(
    TotalHP * 0.032
  + ShootersAndHazards * 0.30
  + Elites * 2.2
  + (HasBoss ? 6.5 + BossHP * 0.018 : 0)
  + MeteorHazardScore
), 1, 100)
```
Where `MeteorHazardScore` is `0` (L1), `3` (L2–3), `7` (L4–6), `10` (L7–9), `13` (L10–12), `16` (L13–15), `19` (L16–18), `21` (L19–21), `23` (L22–24).

---

## BEFORE Pass 7.1 (Baseline Audit)
*(Player Level 1 baseline: `5 HP`, `6.5 DPS`, `0` upgrades, `0` spells; bugged hitbox protruded `31 px` past ship nose.)*

| Lvl | Name | Sector | Waves | Enemies | Shooters / Hazards | Elites | Total HP | Est. Coins | Boss (HP) | Difficulty (1–100) | Notes |
|---:|---|---|---:|---:|---:|---:|---:|---:|---|---:|---|
| 1 | Milk Run | S1 | 5 | 50 | 11 | 1 | 367 | ~88 | — | **17** | Too hard for L1: 4 twin-fan turrets in W4 + Elite Turret in W5 |
| 2 | Deep Space Dairy | S1 | 5 | 62 | 18 | 2 | 536 | ~130 | — | **30** | Huge +13 jump; 7 turrets in W3 + 2 Elites + Meteors ON |
| 3 | Mega Udder-Cruiser | S1 | 4+B | 49 | 17 | 0 | 552 | ~111 | Cruiser (165) | **35** | Prelude waves lighter than L2 |
| 4 | Milky Belt Outskirts | S2 | 5 | 61 | 32 | 2 | 658 | ~139 | — | **42** | Solid S2 opener |
| 5 | Pasture Minefield | S2 | 5 | 62 | 38 | 2 | 706 | ~152 | — | **45** | Good S2 step-up |
| 6 | Admiral's Carrier | S2 | 4+B | 53 | 44 | 0 | 937 | ~162 | Carrier (260) | **61** | Strong S2 Boss |
| 7 | Fondue Frontier | S3 | 5 | 54 | 25 | 2 | 521 | ~120 | — | **39** | Unintended dip below L4! |
| 8 | Paladin Bastion | S3 | 5 | 60 | 60 | 2 | 873 | ~196 | — | **60** | Sudden +21 spike (100% hazardous roster) |
| 9 | Cheddar Dreadnought | S3 | 4+B | 44 | 44 | 0 | 934 | ~155 | Dreadnought (340) | **66** | Strong S3 Boss |
| 10 | Glacier Pasture | S4 | 5 | 60 | 60 | 2 | 983 | ~210 | — | **67** | Harder than L11! |
| 11 | Permafrost Armada | S4 | 5 | 60 | 60 | 2 | 898 | ~204 | — | **64** | Dip below L10 |
| 12 | Cryo Sovereign | S4 | 4+B | 44 | 44 | 0 | 1,068 | ~166 | Sovereign (430) | **75** | Strong S4 Boss |

---

## AFTER Pass 7.1 (Ship Hitbox Alignment & Balanced Curve)
*(Player ship enlarged `88 px → 116 px` with centered `19×72` fair hitbox strictly inside hull, nose muzzle at `(54, 4)`, L1 turrets kept single-shot, Drone HP `4.5→3.5`, Weaver HP `8→7`, Turret HP `11→9.5` / fire `1.65→1.85s` / speed `295→270`, Boss 1 HP `165→150`, L2–3 meteor cadence `4.8–6.4s`.)*

| Lvl | Name | Sector | Waves | Enemies | Shooters / Hazards | Elites | Total HP | Est. Coins | Boss (HP) | Difficulty (1–100) | Delta |
|---:|---|---|---:|---:|---:|---:|---:|---:|---|---:|---:|
| 1 | Milk Run | S1 | 4 | 27 | 5 | 0 | 149 | ~44 | — | **6** | -11 |
| 2 | Deep Space Dairy | S1 | 5 | 42 | 9 | 1 | 283 | ~80 | — | **17** | -13 |
| 3 | Mega Udder-Cruiser | S1 | 4+B | 38 | 12 | 0 | 404 | ~88 | Cruiser (150) | **29** | -6 |
| 4 | Milky Belt Outskirts | S2 | 5 | 61 | 32 | 2 | 605 | ~139 | — | **40** | -2 |
| 5 | Pasture Minefield | S2 | 5 | 62 | 38 | 2 | 682 | ~152 | — | **45** | 0 |
| 6 | Admiral's Carrier | S2 | 4+B | 53 | 44 | 0 | 918 | ~162 | Carrier (260) | **61** | 0 |
| 7 | Fondue Frontier | S3 | 5 | 60 | 45 | 2 | 670 | ~167 | — | **49** | +10 |
| 8 | Paladin Bastion | S3 | 5 | 60 | 60 | 2 | 850 | ~196 | — | **60** | 0 |
| 9 | Cheddar Dreadnought | S3 | 4+B | 44 | 44 | 0 | 918 | ~155 | Dreadnought (340) | **65** | -1 |
| 10 | Glacier Pasture | S4 | 5 | 52 | 52 | 2 | 826 | ~179 | — | **59** | -8 |
| 11 | Permafrost Armada | S4 | 5 | 60 | 60 | 2 | 922 | ~204 | — | **65** | +1 |
| 12 | Cryo Sovereign | S4 | 4+B | 44 | 44 | 0 | 1,068 | ~166 | Sovereign (430) | **75** | 0 |

### Curve Consistency Check (Pass 7.1)
- **Sector Openers (strictly rising):** `L1 (6) < L4 (40) < L7 (49) < L10 (59)`
- **Mid-Sector Levels (strictly rising):** `L2 (17) < L5 (45) < L8 (60) < L11 (65)`
- **Boss Levels (strictly rising):** `L3 (29) < L6 (61) < L9 (65) < L12 (75)`

---

## AFTER Pass 7.2 (Sectors 5–6 Added — Full 18-Level Campaign Curve)
*(Added Sector 5 "The Caramel Forge" [L13–15], Sector 6 "The Astral Yogurt Rift" [L16–18], 3 new enemy archetypes [`cow_mortar`, `cow_link`, `cow_phaser`], 2 new bosses [`boss_caramel_overlord` 520 HP, `boss_astral_empress` 620 HP], 30-level paced unlock gates, 3 new upgrades [`energy_core`, `lucky_crit`, `spell_mastery`], 3 new spells [`mirror_aegis`, `cream_vortex`, `hyper_beam`] with mobile 3-slot loadout, and 2 new starfighters [`caramel_striker`, `astral_sovereign`].)*

| Lvl | Name | Sector | Waves | Enemies | Shooters / Hazards | Elites | Total HP | Est. Coins | Boss (HP) | Difficulty (1–100) | Gate Unlocks |
|---:|---|---|---:|---:|---:|---:|---:|---:|---|---:|---|
| 1 | Milk Run | S1 | 4 | 27 | 5 | 0 | 149 | ~55 | — | **6** | Starter: Shuttle, Nova Bomb, Core 5 Upgrades |
| 2 | Deep Space Dairy | S1 | 5 | 42 | 9 | 1 | 283 | ~104 | — | **17** | — |
| 3 | Mega Udder-Cruiser | S1 | 4+B | 38 | 12 | 0 | 404 | ~95 | Cruiser (150) | **29** | Unlocks: Cream Interceptor, EMP Zap, Endless |
| 4 | Milky Belt Outskirts | S2 | 5 | 61 | 32 | 2 | 605 | ~181 | — | **40** | — |
| 5 | Pasture Minefield | S2 | 5 | 62 | 38 | 2 | 682 | ~198 | — | **45** | — |
| 6 | Admiral's Carrier | S2 | 4+B | 53 | 44 | 0 | 918 | ~188 | Carrier (260) | **61** | Unlocks: Butter Dreadnought, Wingman, Energy Core |
| 7 | Fondue Frontier | S3 | 5 | 60 | 45 | 2 | 670 | ~216 | — | **49** | — |
| 8 | Golden Bastion | S3 | 5 | 60 | 60 | 2 | 850 | ~255 | — | **60** | — |
| 9 | Cheddar Dreadnought | S3 | 4+B | 44 | 44 | 0 | 918 | ~179 | Dreadnought (340) | **65** | Unlocks: Nova Valkyrie, Mirror Aegis, Lucky Crit |
| 10 | Glacier Pasture | S4 | 5 | 52 | 52 | 2 | 826 | ~234 | — | **59** | — |
| 11 | Permafrost Armada | S4 | 5 | 60 | 60 | 2 | 922 | ~265 | — | **65** | — |
| 12 | Cryo Sovereign | S4 | 4+B | 44 | 44 | 0 | 1,068 | ~192 | Sovereign (430) | **75** | Unlocks: Caramel Striker, Cream Vortex, Spell Mastery |
| 13 | Molten Creamway | S5 | 5 | 56 | 56 | 2 | 866 | ~261 | — | **65** | Introduces Caramel Mortar & Forge Striker |
| 14 | Foundry Crucible | S5 | 5 | 62 | 62 | 2 | 1,024 | ~292 | — | **72** | — |
| 15 | Forge Overlord | S5 | 4+B | 42 | 42 | 0 | 1,194 | ~198 | Overlord (520) | **83** | Unlocks: Astral Sovereign, Hyper Milk Beam |
| 16 | Rift Horizon | S6 | 5 | 56 | 56 | 2 | 944 | ~310 | — | **70** | Introduces Astral Phaser |
| 17 | Nebula Singularity | S6 | 5 | 65 | 65 | 2 | 1,094 | ~344 | — | **78** | — |
| 18 | Astral Empress | S6 | 4+B | 39 | 39 | 0 | 1,265 | ~208 | Empress (620) | **89** | Sector 6 Boss Finale (headroom `90–100` for L19–30+) |

### Full 18-Level Curve Consistency Check (Pass 7.2)
- **Sector Openers (strictly rising):** `L1 (6) < L4 (40) < L7 (49) < L10 (59) < L13 (65) < L16 (70)`
- **Mid-Sector Levels (strictly rising):** `L2 (17) < L5 (45) < L8 (60) < L11 (65) < L14 (72) < L17 (78)`
- **Boss Levels (strictly rising):** `L3 (29) < L6 (61) < L9 (65) < L12 (75) < L15 (83) < L18 (89)`
- **Within-Sector Escalation:** Every sector climbs monotonically (`S1: 6→17→29`, `S2: 40→45→61`, `S3: 49→60→65`, `S4: 59→65→75`, `S5: 65→72→83`, `S6: 70→78→89`), leaving `90–100` reserved for future Sectors 7–10 (Levels 19–30+).


---

## AFTER Pass 11.1 (Sectors 7–8 Added — Full 24-Level Campaign Curve)
*(Added Sector 7 "The Matcha Monsoon" [L19–21] & Sector 8 "The Obsidian Milk-Core" [L22–24], 3 new enemy archetypes [`cow_tesla` 21 HP, `cow_lancer` 19 HP, `cow_prism` 24 HP], 2 new bosses [`boss_matcha_matriarch` 700 HP, `boss_obsidian_titan` 760 HP], 2 late-campaign starfighters [`ship_matcha_tempest`, `ship_obsidian_monarch`], 1 new apex upgrade [`overdrive_amp` — Super Amplifier], 4 new medals [22 total, 72 ★ max], 8-sector Endless mode rotation, and moved `triggers_campaign_celebration` from L18 to L24. Note: L1–L2 reflect Pass 10.2's interactive tutorial wave tuning.)*

| Lvl | Name | Sector | Waves | Enemies | Shooters / Hazards | Elites | Total HP | Est. Coins | Boss (HP) | Difficulty (1–100) | Gate Unlocks |
|---:|---|---|---:|---:|---:|---:|---:|---:|---|---:|---|
| 1 | Milk Run | S1 | 4 | 21 | 5 | 0 | 128 | ~38 | — | **6** | Starter: Shuttle, Nova Bomb, Core 5 Upgrades |
| 2 | Deep Space Dairy | S1 | 5 | 35 | 9 | 1 | 234 | ~68 | — | **15** | — |
| 3 | Mega Udder-Cruiser | S1 | 4+B | 38 | 12 | 0 | 404 | ~76 | Cruiser (150) | **29** | Unlocks: Cream Interceptor, EMP Zap, Endless |
| 4 | Milky Belt Outskirts | S2 | 5 | 61 | 32 | 2 | 605 | ~143 | — | **40** | — |
| 5 | Pasture Minefield | S2 | 5 | 62 | 38 | 2 | 682 | ~156 | — | **45** | — |
| 6 | Admiral's Carrier | S2 | 4+B | 53 | 44 | 0 | 918 | ~150 | Carrier (260) | **61** | Unlocks: Butter Dreadnought, Wingman, Energy Core |
| 7 | Fondue Frontier | S3 | 5 | 60 | 45 | 2 | 670 | ~171 | — | **49** | — |
| 8 | Golden Bastion | S3 | 5 | 60 | 60 | 2 | 850 | ~204 | — | **60** | — |
| 9 | Cheddar Dreadnought | S3 | 4+B | 44 | 44 | 0 | 918 | ~163 | Dreadnought (340) | **65** | Unlocks: Nova Valkyrie, Mirror Aegis, Lucky Crit |
| 10 | Glacier Pasture | S4 | 5 | 52 | 52 | 2 | 826 | ~187 | — | **59** | — |
| 11 | Permafrost Armada | S4 | 5 | 60 | 60 | 2 | 922 | ~212 | — | **65** | — |
| 12 | Cryo Sovereign | S4 | 4+B | 44 | 44 | 0 | 1,068 | ~179 | Sovereign (430) | **75** | Unlocks: Caramel Striker, Cream Vortex, Spell Mastery |
| 13 | Molten Creamway | S5 | 5 | 56 | 56 | 2 | 866 | ~209 | — | **65** | Introduces Caramel Mortar & Forge Striker |
| 14 | Foundry Crucible | S5 | 5 | 62 | 62 | 2 | 1,024 | ~234 | — | **72** | — |
| 15 | Forge Overlord | S5 | 4+B | 42 | 42 | 0 | 1,194 | ~188 | Overlord (520) | **83** | Unlocks: Astral Sovereign, Hyper Milk Beam |
| 16 | Rift Horizon | S6 | 5 | 56 | 56 | 2 | 944 | ~249 | — | **70** | Introduces Astral Phaser |
| 17 | Nebula Singularity | S6 | 5 | 65 | 65 | 2 | 1,094 | ~276 | — | **78** | — |
| 18 | Astral Empress | S6 | 4+B | 39 | 39 | 0 | 1,265 | ~201 | Empress (620) | **89** | Unlocks: Matcha Tempest, Super Amplifier (`overdrive_amp`) |
| 19 | Jade Squall | S7 | 5 | 54 | 54 | 2 | 1,066 | ~348 | — | **76** | Introduces Storm Tesla & Monsoon Lancer |
| 20 | Monsoon Conduit | S7 | 5 | 60 | 60 | 2 | 1,249 | ~420 | — | **83** | — |
| 21 | Tempest Matriarch | S7 | 4+B | 36 | 36 | 0 | 1,354 | ~252 | Tempest Matriarch (700) | **94** | Unlocks: Obsidian Monarch (`ship_obsidian_monarch`) |
| 22 | Core Breach | S8 | 5 | 54 | 54 | 2 | 1,186 | ~384 | — | **82** | Introduces Void Prism |
| 23 | Singularity Vault | S8 | 5 | 62 | 62 | 2 | 1,377 | ~463 | — | **90** | — |
| 24 | Obsidian Titan | S8 | 4+B | 32 | 32 | 0 | 1,425 | ~263 | Obsidian Milk-Titan (760) | **98** | Campaign Finale Celebration (`triggers_campaign_celebration = true`) |

### Full 24-Level Curve Consistency Check (Pass 11.1)
- **Sector Openers (strictly rising):** `L1 (6) < L4 (40) < L7 (49) < L10 (59) < L13 (65) < L16 (70) < L19 (76) < L22 (82)`
- **Mid-Sector Levels (strictly rising):** `L2 (15) < L5 (45) < L8 (60) < L11 (65) < L14 (72) < L17 (78) < L20 (83) < L23 (90)`
- **Boss Levels (strictly rising):** `L3 (29) < L6 (61) < L9 (65) < L12 (75) < L15 (83) < L18 (89) < L21 (94) < L24 (98)`
- **Within-Sector Escalation:** Every sector climbs strictly (`S1: 6→15→29`, `S2: 40→45→61`, `S3: 49→60→65`, `S4: 59→65→75`, `S5: 65→72→83`, `S6: 70→78→89`, `S7: 76→83→94`, `S8: 82→90→98`). All 8 boss levels use `0` prelude elites so each boss remains the encounter centerpiece.
