# ARCHITECTURE.md — Godot 4 (GDScript) Technical Spec

## 1. Directory Structure
res://
├── autoloads/
│   ├── event_bus.gd        # Global decoupled signals
│   ├── game_state.gd       # Persistent coins, upgrades, current level, JSON save/load
│   └── time_manager.gd     # World time-scale controller (for Time Slow power-up)
├── resources/              # Custom Resource definitions (.gd) + data instances (.tres)
│   ├── weapon_data.gd
│   ├── enemy_data.gd
│   ├── boss_data.gd
│   ├── pickup_data.gd
│   ├── wave_data.gd
│   ├── level_data.gd
│   └── upgrade_data.gd
├── scenes/
│   ├── main/               # Main loop, level runner, parallax background
│   ├── player/             # Player scene, vertical controller, weapon emitter
│   ├── enemies/            # BaseEnemy, BossEnemy, movement patterns
│   ├── projectiles/        # Pooled player & enemy bullets
│   ├── pickups/            # Coins, HP, Weapons, Power-ups
│   └── ui/                 # HUD (HP, coins, active buffs, boss bar), Upgrade Shop
└── assets/                 # Placeholder shapes in Phase 2 -> final art/SFX in Phase 3

## 2. Core Architectural Rules (For LLM Prompting)
1. **Strict Decoupling via EventBus:**
   - Enemies never reference the HUD or Shop directly. They emit `EventBus.enemy_killed.emit(enemy_data, global_position)`.
   - The power-up spawner uses `wave_enemy_count` to track remaining enemies. Each ordinary kill yields either a weighted power-up or a coin via `coin_drop_requested`. The final ordinary kill in each wave always yields a power-up.
   - HUD and shop transitions use EventBus. Sentinel defeat yields the 12-coin burst through `boss_defeated`.
2. **Data-Driven Content via Custom Resources:**
   - Never hardcode enemy HP, speed, or weapon damage inside scripts.
   - Every enemy, weapon, wave, and upgrade is a `.tres` Resource. Adding Level 2 or a new enemy means creating a data resource, not duplicating scripts.
3. **Custom Time Scale (TimeManager):**
   - Do NOT use `Engine.time_scale` for the Time Slow power-up (it slows the player and UI animations too).
   - Expose `TimeManager.world_scale` (default `1.0`, Time Slow = `0.35`).
   - Enemies, enemy projectiles, wave timers, and parallax scroll multiply `delta * TimeManager.world_scale`.
   - Player movement, player fire rate, and HUD timers use raw `delta`.
4. **Object Pooling (Android 60 FPS Stability):**
   - Pre-instantiate pools for player bullets, enemy bullets, and coins at level start.
   - Recycle objects back to the pool when hitting targets or triggering `VisibleOnScreenNotifier2D.screen_exited`.
5. **Collision Layers (Strict Bitmasking):**
   - Layer 1: Player
   - Layer 2: Player Projectiles (masks Layer 3)
   - Layer 3: Enemies
   - Layer 4: Enemy Projectiles (masks Layer 1)
   - Layer 5: Pickups (masks Layer 1)
   - Layer 6: Pickup Magnet Area (masks Layer 5)
6. **Persistence:**
   - Serialize the `GameState` dictionary to `user://save_data.json` after each shop purchase, level completion, and defeat. Commit purchases and progression to the live profile after the save succeeds.
   - `current_level` stores the next playable level. Sentinel victory loops to Level 1 and keeps the wallet and upgrades.
