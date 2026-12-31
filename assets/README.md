# Pond Scum animation kit

Open [the motion viewer](../motion/viewer.tscn) in Godot 4.8 and press **F6**. **F5** launches [Survival](../game/README.md). Press **F** in the pond to switch to Free Swim. The [creature lineup](../output/motion/creatures.mp4) and [feeding study](../output/motion/gulp.mp4) are silent, looping, 60 fps previews. The feeding study shows the timing of a turn and a bite using a scripted route.

## Inspect a pose

Pick a specimen on the left. Choose a clip below it. **Sequence** combines a bite, a dash and a hit with a continuous swim. Watch the Colony's two buds as you play it slowly.

| Control | Function |
| --- | --- |
| Up / Down | Previous or next specimen |
| Tab | Next clip |
| Space | Play or pause |
| Left / Right | Pause and step one frame at a time, including across the seam |
| P | Show the fixed pivot and the tile boundary |
| Z | Toggle between overview and detail |
| Timeline | Scrub with the mouse |
| Speed button | Cycle through 1×, 1.5×, 0.25× and 0.5× |

The inspector repeats actions so you can check the recovery. The SpriteFrames resources mark them as one-shots. Choosing a different clip in the inspector deliberately takes you to frame zero.

## Files and animation states

| Actor | Loops | One-shots |
| --- | --- | --- |
| Amoeba, Harpoon, Stomach, Colony | rest, swim | burst, gulp, hurt |
| Rod | swim | |
| Hook virus | drift | latch |
| Lancer | swim | charge |
| Thorn wheel | spin | fold |
| Whisker | forage | pull |
| Ink sac | drift | swell |
| Shieldback | swim | block |
| Bud pair | swim | divide |
| Bellmouth | feed | windup |
| Separate feeding wheel | spin | windup |
| Biomass, dart, moss | float, fly, sway respectively | |

Every cell form uses a 256 × 256 tile with the nucleus at (128, 128). Facing right is zero rotation. Keep contact checks on the nucleus. A flagellum or bud can extend well past it. The scale in [catalog.json](catalog.json) is a suggested relative display scale. The game owns movement, contact checks, damage and the exact time a meal counts.

## In a Godot scene

For simple playback, drag a [SpriteFrames resource](frames) onto the Sprite Frames field of an AnimatedSprite2D with Centered enabled and Offset at zero. Each resource references its own sheets in [sprites](sprites). Preserve the res://assets directory when moving these files into another project.

For interpolated playback, attach [registered_sprite.gd](../motion/registered_sprite.gd) to a Sprite2D. Select a bank and clip once, then call `seek_seconds(elapsed)` on each process tick. The shader blends premultiplied colors. It accounts for the neighboring tile's UV offset at row changes, the travel of orbiting buds and spinning wheel parts, and the player's elastic deformation. For one-shots, the sampler returns to neutral at the exact end of the action.

For interruptions at arbitrary phases, use [cell_motion.gd](../motion/cell_motion.gd) on a Sprite2D child called Cell. Keep the swim clock running and layer the action weights on that pose. This avoids restarting the tail wave or snapping satellites back to their starting positions. These overlays use the live swim pose, so they differ slightly from the separately baked neutral-to-neutral actions.

```gdscript
extends Node2D

var elapsed := 0.0
var last_burst := -1.0
var last_gulp := -1.0
var last_hit := -1.0

func _ready() -> void:
    $Cell.select(preload("res://assets/frames/colony.tres"), &"swim")

func _process(delta: float) -> void:
    elapsed += delta
    $Cell.pose_at(elapsed, elapsed - last_burst, elapsed - last_gulp, elapsed - last_hit)

func on_gulp() -> void:
    last_gulp = elapsed
```

Set the other timestamps on their corresponding events. The pivot stays fixed. Place collisions on a parent node. The viewer loads all the banks before it starts. In a game, share one bank per species and preload just the ones needed in the next encounter.

## Using the PNGs elsewhere

[The catalog](catalog.json) contains the sheet path, columns, rows, tile dimensions, pivot, clip duration, playback rate and loop flag. Tiles are straight-alpha PNGs in row-major order from the upper left. Ignore unused tiles after the frame count. Do not trim frames independently or append frame zero to a loop. Use linear filtering with edge clamping and disable automatic mipmaps on the sheets.

Use elapsed seconds to calculate the sample position. The usual sampling rate is 60 Hz. Burst uses 11 poses over exactly 180 ms, so use the per-clip duration. Each sheet starts at its actor's neutral pose. The last sample is one interval before the end. The first frame is the continuation. The [source](source/pond.js) includes a sampler as well as the editable Canvas 2D rigs.

## Rebuild and test

Node 24 was used for the tools. Run the following from the project root with the development dependencies installed. The exported assets and Godot viewer work without Node.

```sh
npm install
npm run bake
npm test
godot --headless --path . --import
godot --headless --path . --script res://motion/check.gd
```

The baker renders at double resolution, downsamples into a fixed tile and checks the decoded pixels, transparent margins, neighboring frames, neutral poses and loop boundary. The Godot check tests tile coordinates and interpolation at several simulated refresh rates, including backward stepping and mid-swim actions. For a different OS or graphics library, regenerate and test on the same machine because rasterization may differ by a few channel values.

To regenerate the preview files, run `node tools/reel.cjs` with FFmpeg and its libopenh264 encoder on the path. The study uses the same rigs, with a scripted swimming path, a closing membrane and pickup particles. All art and motion here are generated locally.
