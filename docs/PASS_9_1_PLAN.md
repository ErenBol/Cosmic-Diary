# Pass 9.1 Implementation Plan — Cohesive Space-Dairy UI Overhaul & Arcade Feel

## Goal Description
Replace the flat admin-panel UI feel with a charming, chunky, ink-outlined **Space-Dairy Cockpit** UI language matching `player_ship.png` and `planet_01.png`, with clear visual hierarchy on every screen, clean atmospheric backgrounds with zero placeholder circles, an unmistakable Level Map with player ship beacon + primary Launch CTA, a collectible Trophy Showcase for Medals, a lighter gameplay HUD with crystal-clear ability states (keeping the HP display intact), and juicy arcade feedback.

## Visual System (`autoloads/ui_style.gd` + `scenes/ui/overlay_theme.tres`)
- **Ink & Cel Language:** Thick `#12162A` ink borders (`3px`), chunky `4px` tactile bottom bevels, `8px` cartoon drop shadows, Cream-Milk `#FFF7E8` highlights, Butter-Gold `#FFD166` primary CTAs, Dairy-Teal `#2EC4B6` secondary actions, Quiet Slate `#1B2340` utility pills, Berry-Coral `#FF5C77` danger actions.
- **Tactile Press Response:** `UIStyle.attach_juicy(btn)` squish-and-spring scale animation on all buttons.
- **Counters & Tabs:** Recessed dark-navy counter pills (`#0E1326`) distinct from buttons; chunky Cream-Milk active tabs vs. quiet recessed inactive tabs.

## Execution Waves
- **Wave A:** Create `autoloads/ui_style.gd`, 5 bespoke cartoon-inked medal badge SVGs (`medal_boss.svg`, `medal_star.svg`, `medal_combat.svg`, `medal_hazard.svg`, `medal_spell.svg`), and overhaul `scenes/ui/overlay_theme.tres`; import cleanly.
- **Wave B:** Remove placeholder circles/slanted rings/mid-layer blobs from `scrolling_background.gd`; overhaul `main_menu.tscn/.gd` (open hero title screen + single gold `PLAY` CTA); overhaul `level_select.tscn/.gd` (light floating top bar, bobbing equipped-ship frontier marker, clear progress path, bottom-center `LAUNCH LVL XX` primary CTA).
- **Wave C:** Transform `hangar_overlay.tscn/.gd` Medals into a 2-column collectible Trophy Showcase with 5 category badges, distinct Claimable/Claimed/Locked states, and **flying gold coins** on claim; apply cohesive hierarchy & counting feedback across `upgrade_shop.tscn/.gd`, `upgrade_row.tscn`, `spell_row.tscn`, `settings_overlay.gd`, `how_to_play_overlay.tscn/.gd`, and `endless_checkpoint_overlay.gd`.
- **Wave D:** Lighten `hud.tscn/.gd` (transparent floating TopBar keeping exact HP display untouched, crystal-clear Ready / Cooldown / Empty ability states, rolling Score & Coin counters, dynamic Combo pop, dramatic Boss Warning alert strip, sequential 1-2-3 Level-Complete star pop with chimes & score/coin count-up); add non-UI `TimeManager.trigger_hitstop()` + Elite/Boss impact shockwaves in `vfx_manager.gd`.
- **Wave E:** Run all 4 Godot 4.8 headless gates, Codex CLI read-only diff audit, update `docs/changelog.md` & `walkthrough.md`, and commit cleanly.
