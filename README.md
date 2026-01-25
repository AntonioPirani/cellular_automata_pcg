# Beneath the Burrow

## Project Overview

*Beneath the Burrow* is a top-down 2D pixel-art game prototype developed in Godot 4.4.1, focused on procedural content generation. The player controls a fox character, with which they can move around cave dungeons. This limited area is composed of ground and water tiles. The objective is to find the shiny treasure, which randomly spawns on every floor. Sometimes, the map layout does not allow the player to reach it, so the solution is to use the fox's superpower and generate another map.

The core idea is that every time the player enters the cave, the dungeon layout changes while preserving a safe spawn area and valid gameplay constraints. Cave generation is achieved using the Cellular Automata algorithm, while Borders are statically generated.


## Gameplay 

The player can:

  * Move freely on walkable tiles using WASD and arrow keys;
  * Zoom the camera in and out using the left and right mouse buttons;
  * Trigger actions that regenerate the cave:

    * Power → regenerates the cave by pressing R
    * Dig → advance with the level by pressing Enter or Space

A shiny marker indicates where the treasure lies. The player has to reach it and then advance with the levels. A label on the UI shows which level the player's currently on.



## Scene Structure

```
Main
 ├─ Map (Node2D)
 │   ├─ Ground (TileMapLayer)
 │   ├─ Water (TileMapLayer)
 │   ├─ Overlay (TileMapLayer)
 │   └─ Treasure (Area2D + AnimatedSprite2D)
 ├─ Player (CharacterBody2D)
 │   ├─ AnimatedSprite2D
 │   ├─ CollisionShape2D
 │   ├─ Camera2D
 │   └─ Audios (Node2D)
 ├─ UI (CanvasLayer)
 ├─ Music (AudioStreamPlayer)
 └─ Particles (CPUParticles2D) 
```



## Procedural Generation Pipeline

The cave generation follows these steps:

1. **Grid Initialization**

   * A 2D grid (`MAP_WIDTH x MAP_HEIGHT`) filled with walls

2. **Random Noise Generation**

   * Each cell becomes floor or wall based on a noise density. As of now, the variable is set to 60%

3. **Spawn Area Carving**

   * A fixed square area at the center is cleared for the player spawn

4. **Cellular Automata Smoothing**

   * Multiple iterations smooth the cave based on neighbor rules, based on the global variable `CELLULAR_ITERATIONS`
   * Spawn area is protected from modification

5. **Tile Drawing**

   * Tiles are drawn to the `Ground` TileMapLayer using Godot's in-built terrain system. The water tiles are added in the `Water` TileMapLayer and cover the whole grid. 


6. **Treasure Placement**

   * The treasure finding mechanic is not yet implemented. The player can still advance with the levels no matter where they are. However, a pulsating light will tell them where they have to go to find the (future) treasure.



## Cellular Automata Rules

The algorithm used follows basic principles of Cellular Automata. After randomly generating Floor (Ground) and Wall (Water), the algorithm applies. For each cell:

* Count neighboring wall tiles
* Treat out-of-bounds as walls

Rules:

* If `wall_count > 4` or cell is on border it becomes wall
* Otherwise it becomes floor

The number of iterations controls cave smoothness and represent how many times the algorithm is applied to the grid. One extra step that is taken is the use of a shallow copy: the check for neighbouring cells is done with the old cell grid and the results are written in the new state.


## Player Features

### Movement

* 8-directional movement
* Speed-based movement using `CharacterBody2D`

### Animations

* `walk` – when moving
* `idle` – short inactivity
* `sleep` – long inactivity
* `power` – cave regeneration
* `dig` – level advancement

### Camera

* Camera attached to player
* Smooth zoom in/out with mouse buttons
* Zoom range clamped between minimum and maximum values (0.5 to 4)

### Audio

Each action has a dedicated sound:

| Action   | Sound Type |
| -------- | ---------- |
| Walking  | Looping    |
| Sleeping | Looping    |
| Power    | One-shot   |
| Dig      | One-shot   |

Audio is handled via `AudioStreamPlayer2D` nodes attached to the player.


## Transitions

Scene transitions use a **fade-to-black** overlay. When the player reloads or advances, the screen fades out, the cave regenerates, then fades back in. This is done using a `CanvasLayer` node with a `ColorRect` child node set with animations.

## CPU Particles

A particle generator is added in the main scene using a `CPUParticle2D` object. By setting a water drop image as its texture and changing various parameters, a water drop effect is achieved, simulating the stalactites inside the cave.


## Where to play

To play this game, simply download the ZIP folder and click on the .exe file. 
You can download it from https://github.com/AntonioPirani/cellular_automata_pcg or https://anto14.itch.io/beneath-the-burrow

## Credits

Tileset asset: https://schwarnhild.itch.io/basic-caves-and-dungeons-tileset-32x32-pixels

Character sprite: https://elthen.itch.io/2d-pixel-art-fox-sprites

Background music: https://pixabay.com/sound-effects/film-special-effects-waterdrops-cave-echo-sounds-230896/

Power actived sound effect: https://pixabay.com/ound-effects/film-special-effects-magical-rock-spell-190273/

Jump/dig sound effect: https://pixabay.com/sound-effects/film-special-effects-cartoon-jump-6462/

Walking sound effect: https://pixabay.com/sound-effects/film-special-effects-sand-walk-106366/

Sleeping sound effect: https://pixabay.com/sound-effects/nature-dog-sleeping-1-68344/

Transition screen: https://www.youtu
be.com/watch?v=Shj_QVwrefY

CA algorithm inspiration: https://www.youtube.com/watch?v=slTEz6555Ts