# Handoff: Pass 5.2 Wave A2 — Fullscreen `expand`, Live Bounds, X/Y Player Drag & Enemy Scaling

## Role & Rules
- Follow `AGENTS.md`, `ARCHITECTURE.md`, `GAME_DESIGN.md`, and `ART_DIRECTION.md`.
- Engine: **Godot 4.8**, strictly typed GDScript, zero warnings, zero ObjectDB leaks.
- World entities must use `TimeManager.get_world_delta(delta)`.
- Communicate across systems via `EventBus`.
- Do NOT touch `.tscn` files, `assets/`, `docs/changelog.md`, or any UI scenes (`scenes/ui/*`).
- Do NOT run `git commit`, `git push`, or `Godot --headless` (AGY will run the Godot headless import/scene gates after both A1 and A2 complete).

## Allowed Files to Edit (ONLY these files)
1. `project.godot`
2. `autoloads/ui_safe_area.gd`
3. `scenes/main/main.gd`
4. `scenes/main/scrolling_background.gd`
5. `scenes/player/player.gd`
6. `scenes/enemies/base_enemy.gd`
7. `scenes/enemies/boss_enemy.gd`
8. `scenes/enemies/wave_spawner.gd`
9. `scenes/spells/nova_bomb.gd`
10. `scenes/spells/emp_pulse.gd`
11. `scenes/enemies/milk_mine.gd`

## Requirements

### 1. Fullscreen `expand` + 2D Desktop Input (`project.godot`)
- Set `display/window/stretch/aspect="expand"` (keep `display/window/stretch/mode="canvas_items"` and `display/window/handheld/orientation=4` and `application/config/quit_on_go_back=false`).
- Add `move_left` (`A` = physical_keycode `65`, Left Arrow = `4194319`) and `move_right` (`D` = physical_keycode `68`, Right Arrow = `4194321`) input actions matching the exact `InputEventKey` format of `move_up` / `move_down`.

### 2. Safe Area Math for `"expand"` (`autoloads/ui_safe_area.gd`)
- Update `UISafeArea.get_margins(viewport: Viewport) -> Vector4` to match `stretch/aspect="expand"`:
  - Remove the `"keep"` pillarbox/letterbox `rendered_origin` calculation.
  - Under `"expand"`, the visible viewport fills the full physical window edge-to-edge, so compute `scale_x = float(window_size.x) / viewport_size.x` and `scale_y = float(window_size.y) / viewport_size.y`.
  - Map `safe_area` directly:
    - `left = maxf(float(safe_area.position.x), 0.0) / scale_x`
    - `top = maxf(float(safe_area.position.y), 0.0) / scale_y`
    - `right = maxf(float(window_size.x - safe_area.end.x), 0.0) / scale_x`
    - `bottom = maxf(float(window_size.y - safe_area.end.y), 0.0) / scale_y`
  - Keep clamping to `[0.0, MAX_INSET_RATIO * viewport_size]` and keep desktop/headless returning `Vector4.ZERO`.

### 3. Dynamic Camera Framing (`scenes/main/main.gd`)
- Reference `@onready var _camera: Camera2D = $Camera2D`.
- Center `_camera.position = get_viewport_rect().size * 0.5` in `_ready()` and whenever `get_viewport().size_changed` fires, so `1280×720` (16:9) and `1600×720+` (~20:9) stay framed edge-to-edge without shifting the world origin.

### 4. Full X/Y Relative Touch Drag & Desktop 2D Movement (`scenes/player/player.gd`)
- Keep active-finger tracking (`_active_touch_index`) in `_unhandled_input()` so UI taps never teleport or hijack steering.
- On `InputEventScreenDrag` (when `drag.index == _active_touch_index`), apply relative **X and Y** delta (`position + drag.relative`).
- In `_physics_process(delta)`, read `var move_input: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")` and move by `move_input * MOVE_SPEED * delta` when `move_input != Vector2.ZERO`.
- Replace `_move_to_y` with `_move_to(target_pos: Vector2)` clamping cleanly inside live safe viewport bounds:
  - Read `var safe: Vector4 = UISafeArea.get_margins(get_viewport())` and `var viewport_size: Vector2 = get_viewport_rect().size`.
  - `min_x = safe.x + 40.0`
  - `max_x = maxf(min_x, minf(viewport_size.x - safe.z - 90.0, viewport_size.x * 0.78))`
  - `min_y = safe.y + TOP_SCREEN_PADDING`
  - `max_y = maxf(min_y, viewport_size.y - safe.w - BOTTOM_SCREEN_PADDING)`
- Connect `get_viewport().size_changed` in `_ready()` to re-clamp player position cleanly. Start player at `Vector2(maxf(RAIL_X, safe.x + 100.0), viewport_size.y * 0.5)`.

### 5. Viewport-Adaptive Background & Live Combat Bounds
- **`scenes/main/scrolling_background.gd`**:
  - Replace hardcoded `1800.0` / `1620.0` horizontal loop lengths with viewport-aware loops (e.g. `var planet_loop: float = maxf(viewport_size.x + 520.0, 1800.0)`, `var asteroid_loop: float = maxf(viewport_size.x + 360.0, 1620.0)`) and spread nebula/star/dust/asteroid loops across the full live `viewport_size.x` so ultrawide `1600×720` screens have zero gaps or seams.
- **`scenes/enemies/base_enemy.gd` & `scenes/enemies/wave_spawner.gd`**:
  - Replace hardcoded `1280` assumptions for `hold_x_min`/`hold_x_max`: treat `EnemyData.hold_x_min`/`hold_x_max` as reference values authored for `REFERENCE_WIDTH = 1280.0` and scale them dynamically by `viewport.size.x / REFERENCE_WIDTH` (clamped inside `[viewport.position.x + viewport.size.x * 0.55, viewport.end.x - effective_width * 0.65]`) in both `WaveSpawner._spawn_enemy` and `BaseEnemy._pick_hold_x`.
  - Scale **standard enemies** visually and collision-wise by `STANDARD_SCALE_MULT = 1.30` (effective display width = `enemy_data.target_width * 1.30`, hitbox radius = `effective_width * 0.41`, and update `get_spawn_y_bounds` and `_apply_enemy_separation` to use effective scaled width so formations stay cleanly inside bounds and never overlap!).
  - In `WaveSpawner._prepare_formation`: enforce minimum vertical spacing based on scaled enemy widths so formations don't overlap vertically.
- **`scenes/enemies/boss_enemy.gd`**:
  - Scale bosses by `BOSS_SCALE_MULT = 1.05` (overriding standard enemy `1.30` scaling cleanly so bosses stay around `~1.05×`!).
  - Replace fixed `HOLD_X = 1040.0` with a dynamic `_get_hold_x() -> float` computed from `get_viewport_rect()` (e.g., `viewport.end.x - maxf(effective_width * 0.5 + 88.0, viewport.size.x * 0.18)` so it stays `~1040` at `1280px` and scales smoothly on `1600px+`).
  - Keep beam warning/firing length and carrier muzzle/minion bounds derived from live `get_viewport_rect()` and scaled boss width.
- **`scenes/spells/nova_bomb.gd`, `scenes/spells/emp_pulse.gd`, `scenes/enemies/milk_mine.gd`**:
  - Ensure all travel distances, max radii, and offscreen bounds derive from live `get_viewport_rect()` (no stale `1280`/`720` constants).

## Acceptance Criteria & Reporting
- All GDScript strictly typed, zero unused parameters/variables, zero warnings.
- Run `git status -s` and `git diff --stat` at the end and confirm ONLY the allowed files above were modified. Report exact modified files and any notes.
