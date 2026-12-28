# GAME_DESIGN.md — Vertical-Rail Side-Scrolling Shmup

## 1. Core Loop
1. **Run Phase (Level):** Player is anchored on a fixed X-coordinate on the left side of the screen and moves strictly along the Y-axis. The environment scrolls right-to-left continuously.
2. **Combat:** Player auto-fires forward (rightward). Waves enter from the right in choreographed wedges, diagonal cascades, sine trains, pincers, and escort columns. Destroying enemies drops coins and occasional power-ups.
3. **Boss Encounter:** Every N levels (e.g., Level 3, 6, 9), the final wave triggers a Boss with a visible HP bar and 2–3 distinct, telegraphed attack phases.
4. **Shop Phase (Between Levels):** Upon clearing all waves in a level, the player enters the Upgrade Shop to spend collected coins on permanent stat upgrades before launching the next level.

## 2. Controls (Android Touch Ergonomics)
- **Movement:** Relative vertical drag. Touching anywhere on the screen and sliding vertically moves the player sprite by the same delta-Y (clamped within top/bottom screen margins). This prevents the player's thumb from covering the character or incoming bullets.
- **Shooting:** Auto-fire enabled by default (eliminates repetitive tapping fatigue).
- **Desktop Dev Fallback:** Up/Down Arrow or W/S keys for rapid local testing.

## 3. 1D-Movement Design Constraints (Critical)
Because the player cannot move horizontally or jump:
- **No Unavoidable Walls:** Enemy formations and bullet patterns must always leave a vertical safe lane at least 1.6x the player's hitbox height.
- **Telegraphing:** Fast horizontal attacks (e.g., boss beams or charging enemies) must show a 0.6s–1.0s warning indicator line on their target Y-lane before firing.
- **Pickup Magnet:** Coins and power-ups drift left and start pulling toward the ship when they overlap its 72 px pickup radius. Each magnet upgrade adds 10 px.
- **Contact Damage:** Each enemy or active beam deals damage once on contact. It can hit again after the ship separates and touches it again. Each enemy projectile is a separate hit.

## 4. In-Run Drops & Power-Ups
Ordinary enemies drop either a coin or a power-up. The last ordinary enemy of a wave guarantees a power-up. Sentinel drops its 12-coin burst.
- **Coin:** Soft currency added to run wallet; spent in between-level shop.
- **HP Restore:** Heals +1 HP (or grants temporary shield if already at max HP).
- **Weapon Crates (Timed, 10s):** Color-coded surprise boxes equip a red five-shot fan, blue piercing lance, green rapid twin, or white homing seekers. Matching crates refresh the timer and award 5 coins. A different color switches weapons immediately. The Base Blaster returns when the timer ends.
- **Double Attack (Timed, 8s):** Doubles fire rate.
- **Time Slow (Timed, 3s):** Slows enemies, enemy bullets, and background scroll to 0.35x speed while keeping player movement and fire rate at 1.0x speed. Only pickups activate it.

## 5. Between-Level Upgrade Shop (Coin Sinks)
- **Hull / Max HP:** Increases max health slots.
- **Base Firepower:** Increases flat projectile damage.
- **Fire Rate:** Reduces cooldown between shots.
- **Coin Magnet:** Expands pickup attraction radius.
- **Power-Up Duration:** Adds 15% per level to Double Attack, Time Slow, and weapon crate timers.
