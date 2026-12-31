# Pass 7.1 — Ship Visual/Hitbox Alignment & Campaign Difficulty Rebalance (Fixes A + B)

## Goals
1. **Fix A — Player Ship Visual Size, Fair Hitbox & Muzzle Alignment:**
   - Enlarge rendered player ship width from `88 px` → `116 px` (`+32%`) so it reads cleanly next to `105–140 px` enemies.
   - Fix the legacy offset hitbox bug (`117×54` at `x=+16.5`, which protruded `31 px` past the ship's nose!) by centering a fair arcade core (`radius=19, height=72` at `position=(2, 0)`) strictly inside the hull.
   - Re-align `Muzzle` (`(54, 4)`), `ThrusterExhaust` (`(-50, 0)`), `GrazeHalo` (`(2, 0)`, `radius=48, height=132`), `ShieldBubble` (`(2, 0)`, `RADIUS_X=76, RADIUS_Y=52`), and Overdrive aura ring (`(2, 0)`, `radius=60`).
2. **Fix B — Onboarding & Campaign Difficulty Curve (Levels 1–12):**
   - Make Levels 1 & 2 genuinely welcoming and beatable by first-time players (Level 1: 4 brisk waves, 0 elites, no twin-fan turrets; Level 2: 1 elite instead of 2, fewer stacked turrets, gentler meteor cadence).
   - Soften Sector 1 base enemy stats (`drone_straight` HP `4.5→3.5`, `weaver_sine` HP `8.0→7.0`, `turret_shooter` HP `11.0→9.5`, fire interval `1.65→1.85s`, projectile speed `295→270 px/s`, Boss 1 HP `165→150`).
   - Smooth Sector 3 & 4 anomalies (raise Level 7 from dip, rebalance Level 8/10/11 so non-boss and boss curves climb monotonically).
   - Document BEFORE and AFTER metrics + consistent 1–100 Difficulty Ratings in `docs/DIFFICULTY_AUDIT.md`.
