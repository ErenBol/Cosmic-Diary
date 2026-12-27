# Changelog

## 2026-12-27

- Fixed Slice 1's seven EventBus signal warnings and three typed node assignment warnings.
- Added data-driven combat, three waves of 5, 6, and 8 enemies, and a 40-coin pool with magnetic pickup. A 120 px bottom lane stays clear, and the final wave leaves 7.5 s to collect drops.
- Added contact damage with 1 s of invulnerability, an EventBus-driven HUD, and R to restart after either result. Level completion saves the wallet and level progress through GameState.
- Godot 4.8 reproduced all ten warnings. Headless import and gameplay smoke passed with warnings treated as errors. The smoke covered bullet damage, pickup and offscreen recycling, wave progression, saving, and both restart paths.

### Slice 2.5

- Switched wave completion to kills only. Surviving fly-through enemies wrap toward the player's current lane with their HP intact. Level 1 now has 5, 6, and 10 enemies across its three waves, with formation turrets in waves 2 and 3.
- Added a 60-shot enemy pool. Turrets aim slow shots at the player's current position. Each hit deals 1 HP when the player is vulnerable and recycles the shot.
- Added debug-only F9 to overwrite the save with defaults and restart. Failed writes preserve the live state and existing save.
- Godot 4.8 headless passed import, combat, and isolated save checks. A stationary bottom-rail run completed the old level in 45 s and could no longer complete it after the fix.
