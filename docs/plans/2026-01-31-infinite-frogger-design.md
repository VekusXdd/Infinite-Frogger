# Infinite Frogger - Game Design Document

## Overview

An endless Frogger-style game with Subway Surfers-inspired infinite progression. Classic gameplay with auto-scrolling tension, designed for quick restarts and "beat your high score" replayability.

## Core Game Loop

The game starts with the frog at the bottom of the screen. The world immediately begins scrolling downward at a slow pace. The player must hop upward to avoid being pushed off the bottom edge (instant death).

### Terrain Generation

The world is divided into rows, procedurally generated as the player advances:
- **Road rows**: 1-3 lane roads with cars/trucks moving left or right at varying speeds
- **River rows**: Water with logs and lilypads floating across. Landing in water = death. Logs carry the frog sideways as they float.
- **Safe rows**: Grass strips that appear every 5-10 rows, giving brief visual breathing room (but auto-scroll never stops)

Rows are generated in "chunks" - a road section (2-4 road rows), then a safe row, then a river section (2-4 river rows), then safe, repeat. This creates rhythm.

### Scoring

Every row crossed adds 1 to your distance score. High score is displayed in the corner and updates silently when beaten.

## Difficulty Progression

### Speed Ramp

The auto-scroll starts slow, then increases gradually:
- **0-100m**: Gentle pace, tutorial-like
- **100-300m**: Comfortable cruising speed
- **300-500m**: Noticeable pressure, less time to think
- **500m+**: Continues ramping, eventually reaching a "max speed" ceiling

### Density Scaling

As distance increases, obstacles become tighter:
- Early game: Roads have 2-3 cars with big gaps. Rivers have plenty of logs.
- Mid game: Roads fill up, gaps shrink. Fewer logs, more precision needed.
- Late game: Near-constant traffic, logs are sparse and often moving fast.

### Pattern Milestones

At specific distances, new challenges unlock:
- **300m**: Cars can now move in both directions on the same road
- **500m**: Crocodiles appear on logs - safe to land on their back, but they submerge briefly (killing you if you're on them)
- **750m**: Trucks appear - longer vehicles that block more space but also create bigger safe gaps behind them
- **1000m+**: All hazards mix freely, maximum chaos

## Controls & Input

### Discrete Hop Movement

The frog moves in tile-sized hops. One input = one hop. No diagonal movement. Four directions: up, down, left, right.

### Input Methods

**Keyboard:**
- Arrow keys or WASD for directional hops
- Each press triggers one hop, no auto-repeat from holding

**Touch/Swipe:**
- Swipe in a direction to hop that way
- Short swipes only - no "drag to move continuously"

### Movement Rules

- Frog cannot hop off the left/right screen edges
- Frog CAN hop backward (down), but the auto-scroll makes this risky
- While on a moving log, the frog drifts with it. Player can hop off anytime.
- Hops are instant - responsive feel is critical

### Death Conditions

- Hit by car/truck
- Land in water (not on log/lilypad)
- Pushed off bottom of screen by auto-scroll
- On a crocodile when it submerges
- Carried off-screen edge by a log

## UI & Game States

### Game States

1. **Title Screen**: Game logo, "Tap to Start" or "Press any key", high score displayed
2. **Playing**: The main game, minimal HUD
3. **Death**: Brief freeze-frame, score flash, instant restart available

### In-Game HUD

Minimal and non-intrusive:
- Current distance: top-center, large readable number
- High score: small text below or beside current distance (e.g., "Best: 847")

### Death & Restart Flow

When the frog dies:
1. Brief pause (0.3s) - screen freezes, frog shows death state
2. Score displays prominently center-screen
3. If new high score: quick "NEW BEST!" flash
4. "Tap to retry" appears immediately
5. Any input restarts instantly

No menus blocking retry. Die → see score → tap → playing again.

### Persistent Data

Only high score saved, using Godot's ConfigFile. Loads on startup, updates when beaten.

## Technical Architecture (Godot 4.6)

### Scene Structure

```
Main.tscn (root)
├── Game.gd (main controller script)
├── Camera2D (follows frog vertically, handles screen bounds)
├── Frog.tscn (player character, instance)
├── WorldGenerator (Node2D - spawns/despawns rows)
├── HUD (CanvasLayer)
│   ├── DistanceLabel
│   └── HighScoreLabel
└── DeathOverlay (CanvasLayer, hidden until death)
```

### Key Scripts

- **Game.gd**: Game state machine (title/playing/dead), auto-scroll speed, score tracking, restart logic
- **Frog.gd**: Input handling, hop movement, collision detection, riding logs
- **WorldGenerator.gd**: Procedural row spawning, difficulty scaling based on distance, cleanup of off-screen rows
- **Row.gd**: Base class for row types (RoadRow, RiverRow, SafeRow)
- **Obstacle.gd**: Base for moving objects (Car, Truck, Log, Lilypad, Crocodile)

### Collision Approach

Using Godot's Area2D for the frog and obstacles:
- Frog has small hitbox at center
- Cars/trucks have Area2D that triggers death on overlap
- Logs/lilypads have Area2D that "captures" frog (parents movement)
- Water rows check if frog is NOT on a log/lilypad = death

Tile-based grid system: frog snaps to grid positions.

## Procedural Generation

### Row Spawning

Rows spawn off-screen at the top and scroll downward. When a row scrolls past the bottom edge, it's freed from memory. WorldGenerator maintains a buffer of ~20 rows visible/near-visible at any time.

### Chunk System

Terrain generates in repeating chunks:
```
[Safe Row]
[Road Row] x 2-4 (random)
[Safe Row]
[River Row] x 2-4 (random)
[Safe Row]
... repeat
```

### Road Row Generation

Each road row picks:
- Direction: left or right (both directions after 300m milestone)
- Speed: random within range, scaled by difficulty
- Vehicle type: cars (short) or trucks (long, after 750m)
- Spawn interval: time between vehicles, tighter at higher difficulty

### River Row Generation

Each river row picks:
- Direction: left or right
- Speed: random within range
- Platform types: logs (long), lilypads (single tile), crocodiles (after 500m)
- Gap size: space between platforms, smaller at higher difficulty

### Seeding

No fixed seed - fully random each run. Every game is unique.

## Summary

| Aspect | Decision |
|--------|----------|
| Direction | Vertical, classic Frogger style |
| Scrolling | Auto-scroll, constantly increasing speed |
| Terrain | Roads (cars/trucks) + Rivers (logs/lilypads/crocs) |
| Scoring | Pure distance (rows crossed) |
| Restart | Instant, zero friction |
| Difficulty | Speed + density + pattern milestones |
| Visuals | Top-down 2D |
| Controls | Discrete hops, keyboard + swipe support |
