# Pass 6.4 Implementation Plan — Energy Bar (Heal vs. Super-Mode), Rare Lucky Drops & Endless Mode

## Scope (Approved)
Grounded in `@gognaa`'s 20 Game Design Mechanics:
1. **Energy Bar: Heal OR Super-Mode (`#8 One Resource, Two Uses` + `#10 The Power Spike`):**
   - Kill/graze-charged 0–100% energy bar (zero passive regen) on bottom-left HUD above two compact touch buttons (`HEAL` & `SUPER`).
   - At 100%, player spends the full tank on **one**:
     - **HEAL:** `+1 HP` (or Shield if already full HP) + clears enemy bullets within `220 px` + mint burst VFX.
     - **SUPER (Overdrive):** `6.0 s` unstoppable power spike — contact & bullet invulnerability, `2.0×` fire rate, `+35%` damage, golden plasma tint & ship aura, flashing warning in the final `2.0 s`.
2. **Rare Lucky Drop (`#15 The Surprise Reward`):**
   - `PickupData.PickupType.JACKPOT_CHEST` (`resources/pickups/jackpot_chest.tres`, `assets/sprites/pickups/pickup_jackpot.svg`).
   - ~5% chance on any guaranteed/elite/power-up drop with a persisted `jackpot_pity` counter guaranteeing a drop at least once every 20 drops.
   - Grants `+25` coins, `+1` random non-full spell charge (or `+10` bonus coins if all full), Shield, brief `0.55 s` slow-mo fanfare, and gold burst VFX.
3. **Endless Mode (`#2 Press Your Luck` + `#18 Tension and Release`):**
   - Unlocked after clearing Level 3 (or via PC-debug `F3`), launched from an `Endless` button on `LevelSelect`.
   - Procedural 5-wave sectors cycling all 9 enemy types + all 4 bosses with escalating sector HP scaling and calm `2.5 s` breather pacing between sectors.
   - All coins collected during Endless flow into an **Unbanked Bounty Pot** whose multiplier grows (`1.0×` → `1.5×` → `2.0×` → `2.5×`...) after each sector boss.
   - After every Endless Boss, `EndlessCheckpointOverlay` offers **STOP & TAKE COINS** (`100%` of multiplied pot banked safely) vs. **KEEP GOING** (`+0.5×` next multiplier; dying salvages only `25%` of base unbanked coins).
   - Persists `endless_best_wave`, `endless_best_sector`, `endless_best_score` in `GameState` (backward-compatible with existing saves, reset on `F9`).

## Verification Gates
- `Godot --headless --path . --import --quit` (exit 0)
- `Godot --headless --path . --quit res://scenes/ui/level_select.tscn` (exit 0)
- `Godot --headless --path . --quit res://scenes/main/main.tscn` (exit 0)
- `Godot --headless --path . --quit` (`main_menu.tscn`, exit 0)
- Read-only Codex CLI diff audit covering persistence migration, Endless pot accounting, Energy Bar/Overdrive safety, and zero campaign regressions.
