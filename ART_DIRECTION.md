# ART_DIRECTION.md — Cosmic Dairy Arcade (Clean Flat Vector)

## 1. Visual Identity & Theme
- **Setting:** Cozy, playful deep-indigo outer space with soft pastel planets, drifting stars, and subtle nebula bands (low contrast so foreground gameplay always pops).
- **Hero:** Compact, rounded retro space shuttle / starfighter (cream-white hull, teal accents, warm orange thruster glow) facing **RIGHT (`→`)**.
- **Enemies (Armored Space Cows):** All enemies and bosses face **LEFT (`←`)**.
  - **Straight Drone (`drone_straight`):** Helmeted jetpack calf in lightweight silver-blue armor zipping forward.
  - **Sine Weaver (`weaver_sine`):** Mischievous spotted cow piloting a compact purple/teal mini-UFO saucer.
  - **Formation Turret (`turret_shooter`):** Heavy armored dairy-mech cow inside a floating brass-and-steel gun pod firing glowing cream/coral plasma-milk orbs.
  - **Boss (`boss_sentinel` -> Mega Udder-Cruiser):** Giant retro-armored mothership piloted by an oversized Commander Cow under a glass dome, firing fanned milk-orb volleys and a telegraphed pressurized **Super Milk Beam**.

## 2. Style Rules (Strict Consistency)
- **Perspective:** Pure 2D flat side profile (0° camera tilt—no 3/4 isometric perspective).
- **Line Work:** Crisp, uniform rounded outlines in deep midnight navy (`#16192C`) at consistent stroke weight (~4px at 128px export scale).
- **Shading:** Clean 2-tone flat cel shading (base fill + 1 soft shadow band + optional tiny flat specular highlight). No photorealistic gradients, grunge textures, or lens flares.
- **Figure-Ground Contrast:**
  - Background stays strictly muted/desaturated (`#121629` to `#2B3258`).
  - Interactive gameplay elements use bright, clean saturation.

## 3. Master Hex Palette
### Background & Parallax (Low Contrast)
- Deep Space Base: `#121629`
- Distant Nebula Band: `#1E2442`
- Mid-Layer Planet / Cloud Tint: `#2E375E` & `#454E7A`
- Subtle Starlight Dots: `#A8B5E0` (low alpha `0.35–0.65`)

### Gameplay Entities (High Readability)
- Outline Ink: `#16192C`
- Hero Hull / Trim / Thruster: `#F4F7FA` / `#2EC4B6` / `#FF9F1C`
- Cow Hide / Spots / Nose: `#FFF9F0` / `#2A2D43` / `#F7B2BD`
- Cow Armor Steel / Brass: `#94A3B8` / `#E2B74B`
- Enemy Danger Bullets (Plasma-Milk Orbs): `#FF5C77` outer glow + `#FFF7E8` milk core
- Boss Milk Beam: `#FFFDF5` bright milk core + `#FFE066` / `#FF5C77` warning telegraph line

### Pickups & Weapon Crates (Instant Color Coding)
- Gold Coin: `#FFD166` (rim `#D99B26`)
- HP / Shield Pickup: `#4ADE80` (mint-green cross/shield)
- Time Slow Pickup: `#60A5FA` (sky-blue hourglass)
- Double Attack Pickup: `#FB923C` (bright orange bolt)
- Red Crate (Fan Shotgun): `#EF4444` (ribbon `#FEF08A`)
- Blue Crate (Piercing Lance): `#3B82F6` (ribbon `#E0F2FE`)
- Green Crate (Hyper Twin): `#22C55E` (ribbon `#DCFCE7`)
- White Crate (Homing Seekers): `#F8FAFC` (ribbon `#A78BFA`)

### UI Theme (HUD & Upgrade Shop)
- Panel Fill: `#1A2038` (alpha `0.92`)
- Panel Border: `#3B4675` (2px rounded corners, radius `12px`)
- Primary Text: `#F8FAFC`
- Secondary / Muted Text: `#94A3B8`
- Action / Buy Button: `#2EC4B6` (hover `#3CD6C7`, disabled `#334155`)

## 4. Asset Directory & Target Specs (Hybrid Pipeline)
```text
res://assets/
├── sprites/
│   ├── characters/     # AI-generated PNGs (transparent, trimmed, crisp edges)
│   │   ├── player_ship.png         (128x128, facing RIGHT)
│   │   ├── enemy_cow_drone.png     (128x128, facing LEFT)
│   │   ├── enemy_cow_ufo.png       (128x128, facing LEFT)
│   │   ├── enemy_cow_turret.png    (144x144, facing LEFT)
│   │   └── boss_milk_cruiser.png   (384x384, facing LEFT)
│   ├── projectiles/    # Native SVGs (exact palette, zero aliasing)
│   │   ├── bullet_base.svg         (32x16)
│   │   ├── bullet_red.svg          (24x24)
│   │   ├── bullet_blue_lance.svg   (64x16)
│   │   ├── bullet_green_twin.svg   (32x12)
│   │   ├── bullet_white_homing.svg (36x18)
│   │   └── bullet_enemy_milk.svg   (28x28)
│   ├── pickups/        # Native SVGs (64x64)
│   │   ├── coin.svg
│   │   ├── pickup_hp.svg
│   │   ├── pickup_double.svg
│   │   ├── pickup_timeslow.svg
│   │   ├── crate_red.svg
│   │   ├── crate_blue.svg
│   │   ├── crate_green.svg
│   │   └── crate_white.svg
│   └── background/     # Native SVGs for 3-layer parallax
│       ├── planet_ringed.svg
│       ├── planet_pastel.svg
│       └── nebula_blob.svg
├── shaders/
│   ├── hit_flash.gdshader
│   ├── milk_beam.gdshader
│   └── time_slow_vignette.gdshader
└── audio/
    ├── sfx/            # Short .wav files (shot, hit, pop, coin, crate, beam, click)
    └── music/          # Looping .ogg track