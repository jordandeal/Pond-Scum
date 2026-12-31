# Pond Scum · Survival

Open [project.godot](../project.godot) in Godot 4.8 and press **F5**. Three red Hook viruses are waiting. The chase and the clock start when you move or Burst. Press **F** to switch to a fresh [Free Swim](free_swim.tscn) pond without threats.

**Try an escape.** Tap a movement key, then wait for a virus to latch. Hold the left mouse button and trace the gold dots around the six green bacteria to your right. Close the loop within 3.5 seconds. The dashed line shows the gap, and the marks over the bacteria show what you'll catch. Getting within half a body length of your trail closes the loop automatically.

## How to survive

- Each attached virus takes one heart after four seconds. The ring and countdown show the **next** hit. Gulp at least one green bacterium to shed every attached virus. Gold dots won't remove them.
- Loop around a loose virus to clear it. Viruses give no biomass and don't count toward your best Gulp. Burst passes through loose viruses safely. It doesn't remove an existing hook or stop its timer.
- Three or more bacteria in one Gulp refill Burst. Otherwise it recharges in three seconds. A green bacterium is worth two biomass. A gold dot is worth one.
- You start with five hearts and get 0.8 seconds of protection after a hit. The chase grows faster and the pack grows from three viruses to nine. Try to beat your best time before closing the game.

| Action | Keyboard or mouse | Controller |
| --- | --- | --- |
| Swim | WASD, arrows, or hold left mouse | Left stick |
| Burst | Space or right click | A |
| Pause or resume | Esc, P, or the pause button | Start |
| Restart | R, or click after the cell ruptures | Y |
| Switch mode and reset | F or the mode name at the bottom | Back |
| Toggle sound | M or the speaker button | |

## Development

- [survival.tscn](survival.tscn) and [free_swim.tscn](free_swim.tscn) share [pond.gd](pond.gd) for movement, Burst, drift, and feeding.
- [hooks.gd](hooks.gd) controls pursuit, spawn pacing, contact, timers, and health.
- [strand.gd](strand.gd) samples the trail and finds closed loops. [trail_view.gd](trail_view.gd) draws the trail, preview, and contraction. [hud.gd](hud.gd) draws the controls and rewards.
- Open [viewer.tscn](../motion/viewer.tscn) and press **F6** to inspect animations.

After importing the assets, run the gameplay checks from the project root with Godot on your PATH.

```sh
godot --headless --path . --script res://game/check.gd
```

To save gameplay screenshots in `tmp/pond/`, run the checks with a display.

```sh
godot --path . --script res://game/check.gd -- --capture
```
