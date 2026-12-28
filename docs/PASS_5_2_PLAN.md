# Pass 5.2 Plan — Mobile Visuals, Fullscreen Scaling, X/Y Drag & Meteor Rain

Source: On-device Android APK test feedback (Dec 28–29, 2026).

## Execution Order

### Wave A — Assets & Fullscreen Scaling (Disjoint — Safe Together)
- **A1 [AGY]:** Generate mobile-sized art assets matching `ART_DIRECTION.md` (bold `#16192C` outlines, existing palette):
  - **Simple UI Icons (SVG):** `assets/sprites/ui/heart_full.svg`, `assets/sprites/ui/heart_empty.svg`
  - **Illustrated Planets (PNG via `generate_images` / Nano Banana, transparent bg, ~256×256):** `assets/sprites/ui/planet_01.png` .. `planet_06.png` (Levels 3 & 6 distinctly larger/cracked Boss planets)
  - **Hazards (PNG via `generate_images` / Nano Banana, transparent bg, ~192×192–256×256):** `assets/sprites/hazards/meteor_rock.png`, `assets/sprites/hazards/meteor_milk_block.png`
  - Verify true alpha transparency (no baked white/black box or checkerboard background), crop tight padding, and run Godot `--import` so `.import` files are generated cleanly.
- **A2 [CODEX]:** Fullscreen `expand` + live bounds + X/Y player movement + enemy scaling:
  - Switch `project.godot` `display/window/stretch/aspect = "expand"` (keep `mode = "canvas_items"`).
  - Update `autoloads/ui_safe_area.gd` to work with `"expand"` (remove `"keep"` pillarbox offset math).
  - Replace hardcoded `1280`/`720` combat/spawn/background bounds with `get_viewport_rect().size` across `scrolling_background.gd`, `wave_spawner.gd`, `base_enemy.gd`, `boss_enemy.gd`, `nova_bomb.gd`, `emp_pulse.gd`, and `milk_mine.gd`.
  - Update `scenes/player/player.gd` to full **X/Y relative touch drag** + safe clamping (`left_safe + 40` to `min(right_safe - 90, viewport_w * 0.78)`), keeping mouse/keyboard 2D movement aligned with the same bounds.
  - Scale standard enemy sprites + collision shapes ~`1.25×–1.35×` (check wave spacing so formations do not overlap; keep bosses around ~`1.05×`).

### Wave B — Meteor Rain Hazard (After A1 + A2)
- **B1 [CODEX]:** Add diagonal **Dairy Meteor Rain** (`scenes/hazards/meteor.tscn/.gd` + `meteor_spawner.gd` wired under a pausable `Hazards` node in `main.tscn/.gd` — explicitly authorized in the handoff; AGY does not touch `main.tscn` concurrently):
  - Light cadence in Levels 2–3, stronger/faster in Sector 2 (Levels 4–6), disabled in Level 1.
  - Brief flashing edge warning marker (`~0.6s`) before entry.
  - Uses `assets/sprites/hazards/meteor_rock.png` and `assets/sprites/hazards/meteor_milk_block.png`.
  - `2–3 HP`, destructible (pop particle + small bonus coin drop chance) or dodgeable via X/Y movement.
  - Cleared by Nova Bomb radius and on level clear; uses `TimeManager.get_world_delta(delta)`.

### Wave C — UI Overhaul (After A1 + A2; AGY Owns `.tscn` Files)
- **C1 [AGY]:**
  - **Upgrade Shop (`scenes/ui/upgrade_shop.tscn/.gd`):** Split into 2 top tabs (**`UPGRADES`** | **`SPELLS`**) so all 5 upgrades and 3 spells fit without scrolling on `720px` height; keep touch-friendly sizing and `focus_mode = FOCUS_NONE`.
  - **Level Select (`scenes/ui/level_select.tscn/.gd`):** Replace rectangular boxes with the 6 planet PNGs (`planet_01.png` .. `planet_06.png`) along a glowing dashed orbit curve (star badges, lock tint, short labels underneath). Implement **touch-anywhere drag scrolling** (`~14px` tap-vs-drag threshold, clamping + smooth inertia, safe `mouse_filter` on child nodes) and hide the bottom scrollbar so it never overlaps the hint text.
  - **HUD (`scenes/ui/hud.tscn/.gd`):** Replace `"HP 5 / 5"` text with **heart icons** (`heart_full.svg` / `heart_empty.svg`, numeric fallback if `max_hp > 8`). Simplify top bar (`Hearts` left, `COINS` center, compact `W 1/3` + icon `Pause`/`Mute` right). Move **`SpellBar`** from bottom-left to **bottom-right** (`>= 64px` touch buttons, keeping `1/2/3` key badges subtle).
  - Verify `main_menu.tscn`, `level_select.tscn`, `upgrade_shop.tscn`, and `hud.tscn` expand edge-to-edge cleanly on both `1280×720` (16:9) and `1600×720` (~20:9).

### Wave D — Verify & Report
- **D1 [AGY]:**
  - Run Godot 4.8 headless verification (all must exit `0` with zero GDScript errors, warnings, or ObjectDB leaks):
    - `Godot --headless --path . --import --quit`
    - `Godot --headless --path . --quit res://scenes/ui/level_select.tscn`
    - `Godot --headless --path . --quit res://scenes/main/main.tscn`
  - Optionally run a quick read-only Codex audit on `git diff`.
  - Update `docs/changelog.md` with Pass 5.2 summary.
  - Stop and give the user a short summary, Android re-export test checklist, and ready-to-run `git add / git commit` command.