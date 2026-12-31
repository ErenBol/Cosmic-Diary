# Campaign Difficulty Audit (Levels 1–12+)

## 1–100 Difficulty Rating Formula (30-Level Horizon)
To keep difficulty ratings objective, consistent, and scalable up to 30+ levels (so Level 12 sits near ~`70–75`, Level 18 near ~`86–90`, and future Levels 19–30 fill `90–100`):

```text
Difficulty (1–100) = clamp(round(
    TotalHP * 0.032
  + ShootersAndHazards * 0.30
  + Elites * 2.2
  + (HasBoss ? 6.5 + BossHP * 0.018 : 0)
  + MeteorHazardScore
), 1, 100)
```
Where `MeteorHazardScore` is `0` (L1), `3` (L2–3), `7` (L4–6), `10` (L7–9), `13` (L10–12), `16` (L13–15), `19` (L16–18).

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

### Curve Consistency Check
- **Sector Openers (strictly rising):** `L1 (6) < L4 (40) < L7 (49) < L10 (59)`
- **Mid-Sector Levels (strictly rising):** `L2 (17) < L5 (45) < L8 (60) < L11 (65)`
- **Boss Levels (strictly rising):** `L3 (29) < L6 (61) < L9 (65) < L12 (75)`
- **Headroom for Planned Sectors 5–6 (L13–18) & Future 30+ Levels:** `76–89` reserved for L13–18, `90–100` reserved for L19–30.
