# Godot MOBA Sample

A minimal top-down MOBA sample built with Godot 4.4 and GDScript. No external
assets — every visual is drawn in code (`_draw()`), so the project is fully
self-contained.

## What is in the game

- **Map**: a 1280x720 arena with a single diagonal lane and two bases
  (blue player base bottom-left, red enemy base top-right).
- **Hero**: one player-controlled hero. Moves with WASD / arrow keys or
  left-click (click-to-move). Auto-attacks the nearest enemy in range.
- **Enemy tower**: sits on the lane and fires projectiles at the nearest
  player unit in range.
- **Minions**: spawn in waves from both bases every 12 seconds, walk the
  lane, and attack any enemy they meet (including the tower and bases).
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

A 20-second recorded gameplay preview is included in the repo:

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
  main.tscn            Game world: ground, lane, HUD
  hero.tscn            Player hero (CharacterBody2D)
  tower.tscn           Enemy tower (StaticBody2D)
  minion.tscn          Lane minion (CharacterBody2D)
  base.tscn            Team base / Nexus (StaticBody2D)
  projectile.tscn      Homing projectile (Node2D)
scripts/
  main.gd              Spawns bases, tower, hero; minion waves; win/lose
  hero.gd              Hero movement (WASD / click) + auto-attack + respawn
  tower.gd             Tower targeting + projectile fire
  minion.gd            Minion lane walk + aggro + attack
  base.gd              Base health + destroy notification
  projectile.gd        Homing projectile, deals damage on arrival
  combat.gd            Shared helper: nearest enemy in a group within range
```

## Notes

- All combat entities have `hp`, `take_damage(amount)` and `is_alive()`,
  and belong to the `player_team` or `enemy_team` group.
- The hero respawns at the player base 3 seconds after dying.
- The tower prioritises the nearest player unit (hero or minion) in range.
