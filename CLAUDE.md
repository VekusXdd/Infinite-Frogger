# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

InfiniteFrogger is an infinite Frogger-style game built with Godot Engine 4.6. The frog navigates procedurally-generated road and river rows while the world scrolls upward with increasing speed.

## Development Commands

- **Run Game**: Press F5 in Godot editor, or `godot --path . --editor`
- **Run Without Editor**: `godot --path .`
- **Export**: Project > Export dialog

## Engine Configuration

- **Engine**: Godot 4.6
- **Rendering**: GL Compatibility (D3D12 on Windows, OpenGL fallback)
- **Language**: GDScript
- **Viewport**: 320×480, 32px tile grid (10 columns × 15 rows)

## Architecture

### Game State Machine
`scripts/Game.gd` manages three states: TITLE → PLAYING → DEAD. High score persists to `user://highscore.save`.

### Infinite World Generation
`scripts/WorldGenerator.gd` generates chunks of 2-4 road or river rows separated by safe rows. Rows spawn above camera and are freed when scrolled off-screen. Difficulty scales with distance:
- Scroll speed: 30 → 120 (based on distance)
- Road speed: 40-80 + 0.05 × distance
- River speed: 30-60 + 0.03 × distance
- Unlocks: bidirectional traffic (300), crocodiles (500), trucks (750)

### Row System
Each row type (`scenes/rows/`) spawns obstacles at intervals:
- **SafeRow**: Static grass tiles
- **RoadRow**: Spawns cars/trucks moving left or right
- **RiverRow**: Spawns logs/lilypads/crocodiles; unplatformed frog drowns

### Player Mechanics
`scripts/Frog.gd` handles grid-based movement with platform riding. When on a log/lilypad, the frog moves with the platform. Supports keyboard (WASD/Arrows) and touch swipe input.

## Physics Layers

| Layer | Name | Purpose |
|-------|------|---------|
| 1 | frog | Player collision |
| 2 | deadly | Hazards (cars, trucks, submerged crocs) |
| 3 | platform | Safe surfaces (logs, lilypads, emerged crocs) |

## Key Files

| File | Purpose |
|------|---------|
| `scripts/Game.gd` | Game state, scoring, scroll speed control |
| `scripts/WorldGenerator.gd` | Procedural chunk generation, difficulty scaling |
| `scripts/Frog.gd` | Player movement, platform riding, death detection |
| `scripts/rows/RoadRow.gd` | Vehicle spawning with direction/speed config |
| `scripts/rows/RiverRow.gd` | Platform spawning, water zone detection |
| `scripts/obstacles/Crocodile.gd` | Submerge/emerge cycle toggling collision layers |

## Input Actions

Configured in project.godot: `move_up`, `move_down`, `move_left`, `move_right`
