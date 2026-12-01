# Godot MOBA Sample (3D)

A 3D MOBA prototype built with Godot 4.4 and GDScript. No external assets —
every model is built from Godot primitives (boxes, cylinders, spheres,
capsules) in code, so the project is fully self-contained. An angled
top-down camera follows the hero, like a classic MOBA.

## The hero

One hero, modelled as a layered knight from primitives — not a plain
capsule. Steel helm with a visor slit, nose guard, gold circlet and a red
plume; pauldrons with blue caps; chest plate with a gold diamond emblem;
blue tabard and belt; shield on the left arm; sword in the right hand; and
a cape. Materials use metal, cloth, leather and skin tones with gold
accents. Preview stills (front, side, back, close-up) are in `preview/`:

- [`preview/hero_front.png`](preview/hero_front.png)
- [`preview/hero_side.png`](preview/hero_side.png)
- [`preview/hero_back.png`](preview/hero_back.png)
- [`preview/hero_closeup.png`](preview/hero_closeup.png)

The stills are rendered by `tools/hero_preview.tscn` (run under a virtual
display: `xvfb-run -a godot --path . tools/hero_preview.tscn`).

## What is in the game

- **Map**: a 3D arena (70x50) with grass terrain, a single diagonal dirt
  lane with stone edges, two bases (blue player base bottom-left, red enemy
  base top-right), and decorations — trees, rocks, grass tufts and flowers
  kept off the lane. Warm sun with shadows, blue sky and light fog.
- **Hero**: one player-controlled knight. Moves with WASD / arrow keys or
  left-click (click-to-move on the ground). Auto-attacks the nearest enemy
  in range when idle. Respawns at the player base 3 seconds after dying.
- **Enemy tower**: a stone tower with a red crystal on top, on the lane.
  Fires projectiles at the nearest player unit in range.
- **Minions**: spawn in waves of 3 from both bases every 12 seconds, walk
  the lane, and attack any enemy they meet (including the tower and bases).
- **Win / lose**: destroy the red enemy base to win. If your blue base is
  destroyed, you lose. Press `R` after the game ends to restart.

## How to run

1. Install Godot 4.4 (or newer 4.x).
2. Open this folder as a Godot project (Project Manager -> Import).
3. Press `F5` (or the Play button) to run the main scene.

Headless smoke test (no window):

```sh
godot --headless --path . --quit-after 180
```

## Gameplay preview

A 20-second recorded 3D gameplay preview is included in the repo:

- [`preview/gameplay-preview.mp4`](preview/gameplay-preview.mp4) — 1280x720,
  30 fps. The hero walks up the lane toward the tower while minion waves
  march and the tower fires.

The preview was recorded with a virtual display (Xvfb) and ffmpeg. The game
has a demo/autoplay mode for recording: the hero walks to the tower on its
own and auto-attacks. Run it with:

```sh
godot --path . -- --demo
```

## Controls

| Input | Action |
| --- | --- |
| WASD / arrow keys | Move the hero |
| Left mouse click | Click-to-move |
| (automatic) | Hero auto-attacks the nearest enemy in range when idle |
| R | Restart after victory / defeat |

## Project structure

```
project.godot          Project settings (main scene, viewport, renderer)
icon.svg               Project icon
scenes/
  main.tscn            Game world: sky, sun, camera, HUD
  hero.tscn            Player hero (CharacterBody3D)
  tower.tscn           Enemy tower (StaticBody3D)
  minion.tscn          Lane minion (CharacterBody3D)
  base.tscn            Team base / Nexus (StaticBody3D)
  projectile.tscn      Homing projectile (Node3D)
scripts/
  main.gd              Builds the map; spawns bases, tower, hero; waves; win/lose
  hero.gd              Hero movement (WASD / click) + auto-attack + respawn + model
  tower.gd             Tower targeting + projectile fire + model
  minion.gd            Minion lane walk + aggro + attack + model
  base.gd              Base health + destroy notification + model
  projectile.gd        Homing projectile, deals damage on arrival
  combat.gd            Shared helper: nearest enemy in a group within range
  model_kit.gd         Shared helpers: materials + primitive mesh instances
  healthbar.gd         Floating billboard health bar (HealthBar3D)
tools/
  hero_preview.tscn    Hero model preview scene (renders the 4 stills)
  hero_shots.gd        Captures front / side / back / close-up PNGs
preview/
  hero_front.png       Hero still — front
  hero_side.png        Hero still — side
  hero_back.png        Hero still — back
  hero_closeup.png     Hero still — close-up (head / torso detail)
  gameplay-preview.mp4 Gameplay video (20 s, 1280x720, 30 fps)
```

## Notes

- All combat entities have `hp`, `take_damage(amount)` and `is_alive()`,
  and belong to the `player_team` or `enemy_team` group.
- The hero respawns at the player base 3 seconds after dying.
- The tower prioritises the nearest player unit (hero or minion) in range.
- Health bars are billboard quads that always face the camera.
