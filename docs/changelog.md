# Changelog

## 2026-12-27

- Fixed Slice 1's seven EventBus signal warnings and three typed node assignment warnings.
- Added data-driven combat, three waves of 5, 6, and 8 enemies, and a 40-coin pool with magnetic pickup. A 120 px bottom lane stays clear, and the final wave leaves 7.5 s to collect drops.
- Added contact damage with 1 s of invulnerability, an EventBus-driven HUD, and R to restart after either result. Level completion saves the wallet and level progress through GameState.
- Godot 4.8 reproduced all ten warnings. Headless import and gameplay smoke passed with warnings treated as errors. The smoke covered bullet damage, pickup and offscreen recycling, wave progression, saving, and both restart paths.
