# Pass 5.5 Plan — The Addiction Loop & Codebase Cleanup

Based on `@gognaa`'s 20 Game Design Mechanics framework (post `2137959034422776174`), Pass 5.5 implements the three highest-impact mechanics for **Cosmic Dairy Arcade** alongside a full-repo dead-code & mobile-copy cleanup pass.

## Goals & Mechanics

### 1. Mid-Run "Dairy Draft" (`#5 Pick One of Three` + `#6 Synergy`)
- After **Wave 1** and **Wave 2** clear (whenever another wave remains in the level), pause gameplay cleanly and present **3 tap-friendly run-only modifier cards**.
- **9 play-changing `RunModData` resources** (`resources/run_mods/*.tres`) grouped into 3 tags (`STRIKE`, `GUARD`, `CHAOS`):
  - **STRIKE (`#FF5C77`):**
    1. `ricochet_milk` — **Ricochet Milk**: Player shots bounce once off the top & bottom viewport edges.
    2. `combo_overclock` — **Combo Overclock**: At `3×+` combo, fire rate boosts `+28%` and bullets tint gold.
    3. `glass_cannon` — **Glass Cannon**: `+40%` weapon damage, but incoming hull hits deal `2` damage.
  - **GUARD (`#4ADE80`):**
    4. `vampire_cream` — **Vampire Cream**: Every `8` enemy kills restores `+1 HP` (or grants Shield if full).
    5. `graze_shield` — **Static Halo**: Every `6` grazes discharges a `120px` mini shock-zap that damages nearby enemies and erases enemy bullets in range.
    6. `second_wind` — **Cream Barrier**: Taking hull damage erases enemy bullets within `180px` and grants `1.2s` brief invulnerability.
  - **CHAOS (`#FFD166`):**
    7. `mine_hijacker` — **Mine Hijacker**: Destroying a Milk Mine or Meteor fires a 4-way friendly shrapnel burst (`2` dmg each).
    8. `spell_recycler` — **Spell Recycler**: Casting a spell has a `40%` chance to refund its charge (and grants `+1` free Nova Bomb immediately on pick if you currently hold `0` total spell charges).
    9. `lucky_magnet` — **Turbo Vacuum**: `+70px` pickup magnet radius and every `4th` coin collected grants `+1` bonus coin.
- **Draft fairness rules:** Never show 3 cards of the same tag; never duplicate an already-picked mod. On the 2nd draft, guarantee at least 1 card matches the 1st pick's tag (marked with a glowing **`SYNERGY!`** pill) and 2 cards come from other tags.
- **3 Tag Synergies (unlocked when both picks share a tag):**
  - **2× STRIKE — `SUPER NOVA ROUNDS`**: Every 5th shot fires a piercing golden mega-bolt (`2.2×` damage).
  - **2× GUARD — `FORTRESS CREAM`**: Instant Shield + every heal/graze pulse grants `+150` bonus score and a `0.6s` mini Time Slow burst.
  - **2× CHAOS — `JACKPOT CASCADE`**: `20%` chance on enemy kill to burst `+2` bonus coins + shrapnel bursts deal `2×` damage.

### 2. Near-Miss Progress Bar & Sub-Second Retry (`#13 So Close` + `#14 Instant Retry`)
- **Real Run Progress (`#13`):** Track exact unfaked run progress `0.0–1.0` across regular waves (each weight `1.0`, fractional by wave kills) and boss wave (weight `1.5`, fractional by boss HP depleted).
- Persist `level_best_progress: Dictionary` per level in `GameState` (backward-compatible with old saves, resettable on `F9`, save-before-commit in `record_level_result`).
- On Defeat, show a clean **So Close Progress Bar** directly above the **Retry Level** button with:
  - Fill to real progress `%` (`You Died Here`)
  - Vertical gold **BEST** tick marker (or `NEW BEST REACH!` badge)
  - Crisp detail line (e.g., `89%  •  Boss had 24 HP left!` or `64%  •  Wave 2 / 3`)
- **Sub-Second In-Memory Retry (`#14`):** Replace `reload_current_scene()` on Retry / Pause Restart / Next Level with `Main.reset_run_in_memory()` — recycling all pools, clearing enemies/hazards/mines/spells/VFX, resetting player/mods/score/HUD cleanly in `<0.1s` with zero scene reload hitch.

### 3. Bullet/Meteor Graze & Rising Combo Pitch (`#1 Risk and Reward` + `#3 Combo Polish`)
- Add a `GrazeHalo` (`Area2D`, radius `78px`, `collision_mask = 12`) around `Player` detecting near-misses against enemy bullets, mines, and meteors.
- Use an `80ms` confirmation window (and per-activation `activation_id` on pooled `EnemyBullet`) so skimming past danger without getting hit triggers `EventBus.player_grazed`:
  - `"GRAZE!"` callout + cyan-gold spark burst + light `15ms` haptic tap
  - Refills combo timer + awards `+60 × mult` score + `+1` bonus coin every 3rd graze
- **Combo Meter Polish:**
  - Add a sleek `4px` Combo Decay Bar directly beneath the HUD `x2..x5` badge.
  - Scale `AudioManager` `enemy_pop` pitch upward per combo multiplier tier (`1.00` to `1.26`) and play a crisp pitched graze chime.

### 4. Whole-Codebase Dead-Code & Mobile-Only Copy Cleanup
- Remove all desktop/PC-only UI text directions (e.g. `"Press R to Retry"`, `"Press R for the Next Level"`, `"Press R to Replay"`, and SpellBar `Hotkey` `"1"/"2"/"3"` labels) while keeping keyboard shortcuts active silently for PC dev testing.
- Audit all scripts/scenes for unused dead code or obsolete remainders from earlier passes (such as duplicate `_result_overlay` in `hud.gd`) and remove only verified-unused code.

---

## Task Division (Single-Writer Safe)

| Wave | Owner | Handoff / Files | Scope |
|---|---|---|---|
| **Plan** | **AGY** | `docs/PASS_5_5_PLAN.md`, `docs/handoffs/pass_5_5_*.md` | Plan docs committed first |
| **A1** | **CODEX** | `docs/handoffs/pass_5_5_a1_core_systems.md` | `RunModData` + 9 `.tres`, `RunModManager`, `EventBus`, `GameState`, `AudioManager`, `ScoreTracker`, `Player`, `PlayerBullet`, `EnemyBullet`, `MilkMine`, `Meteor`, pools/spawners, `VfxManager`, `ScrollingBackground`, `Main` in-memory reset |
| **B1** | **AGY** | `player.tscn`, `main.tscn`, `draft_overlay.tscn/.gd`, `hud.tscn/.gd` | `GrazeHalo` node, `RunModManager` node, `DraftOverlay` 3-card modal, HUD Combo Decay Bar, So Close Progress Bar, PC copy/hotkey removal, `HUD.reset_for_run()` |
| **C1** | **CODEX + AGY** | `docs/handoffs/pass_5_5_b1_cleanup_audit.md` | Whole-codebase dead-code & PC-copy audit + verified cleanup |
| **D1** | **AGY + CODEX** | `docs/changelog.md` | Godot 4.8 headless verification gates + read-only Codex diff review + changelog update |

---

## Verification Gate
All commands must exit `0` with zero GDScript errors, warnings, or ObjectDB leaks:
1. `Godot_v4.8-stable_win64_console.exe --headless --path . --import --quit`
2. `Godot_v4.8-stable_win64_console.exe --headless --path . --quit res://scenes/ui/level_select.tscn`
3. `Godot_v4.8-stable_win64_console.exe --headless --path . --quit res://scenes/main/main.tscn`
4. `Godot_v4.8-stable_win64_console.exe --headless --path . --quit`
