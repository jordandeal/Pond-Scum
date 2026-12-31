# Pond Scum

*A single-cell survival game. Working title, second draft.*

The first time the Bellmouth eats the swarm chasing you, it’s a relief. A few minutes later, it’s stealing your dinner.

You’re an amoeba in a drop of pond water. Swim around a pack of bacteria and cross your own trail. The loop pinches shut like a mouth. Some meals let you grow a new organ. By the time the Bellmouth comes for you, you’ll be big enough to eat it.

A solo, top-down 2D survival roguelite for keyboard or controller. Allow 13-15 minutes per run. The creatures take a few liberties with biology. All numbers are provisional.

## 01 / How to take a bite

Five bacteria are on your tail. A sixth drifts wide of the pack. You can turn back now, but if you want all six you’ll have to cross the path of a charging Lancer.

### Steering and Burst

Use WASD, the arrow keys or the left stick to swim. The nucleus turns as soon as you change direction. Let the jelly around it take a moment to catch up.

Press Space or the bottom face button to use Burst. You dash safely through enemies, covering three body lengths in 0.18 seconds without breaking your trail. If you aren’t steering, you dash the way you last swam. Burst recharges in three seconds.

### The Gulp

1. At full speed you cover six body lengths a second. Your trail lasts 3.5 seconds and thins at the far end. Bacteria swim straight through it to reach you.
2. As you turn back, a dotted line shows where the loop will close. Cross your trail or come within half a body length of it. A lopsided loop works fine.
3. The loop scoops up food and swallows soft prey whose centers fall inside. Armored prey stagger and take a hit. Swallow three or more to refill Burst.

### What the dart leaves behind

Every 0.7 seconds your cell fires at the nearest threat within seven body lengths. Armored targets get priority. The dart skips anything marked for your next bite.

One dart kills a bacterium and leaves a mote of biomass floating in the water. Swallow it instead and you get two on the spot. Eating a creature is also the only way to copy its traits.

There’s no harm in missing. Close an empty loop and your trail disappears. Leave it open and it fades on its own.

Touch a hostile body or a noxious cloud and you lose one of five health points. You’re safe for the next 0.8 seconds. At zero health the cell ruptures and the run ends.

## 02 / Twelve minutes in one drop

Keep the tip of the moss in view during the first growth spurt. A moment ago you had to swim all the way around it. Now you can glide right over it.

### The first minute

- **0:00** Three motes of food curve around the moss. Follow them back across your trail to catch three slow bacteria. The dart waits until the first Gulp or eight seconds, whichever comes first.
- **0:15** A striped Lancer lines up a charge. Darts can crack its armor. Swallow it for a chance to grow a flagellum. If a dart kills it, send in another.
- **0:30** Two spinning wheels crowd the edge of the screen. The water bends toward them and a whole school disappears. The Bellmouth’s first pass misses the starting spot.
- **0:50** A Hook virus drifts into the next school. If it latches on, a ring starts counting down. There’s plenty to eat nearby. One bite shakes it loose.

### As the cell grows

| Time | Place | What changes |
| --- | --- | --- |
| 1:00-4:00 | Moss forest | Duck behind a stem and a charging Lancer will stun itself. At 3:30, a dense school gathers across a fast current. |
| 4:00-8:00 | Open water | Rods are small enough to eat on contact. Bigger hunters take their place in the chase. A swirling current guards a pocket of rare prey. |
| 8:00-12:00 | The waterline | The shallows recede in pulses. You can now swallow Lancers whole. On each pass the Bellmouth pulls schools together, briefly doing the herding for you. |
| 12:00 onward | The last pool | The shore stops receding. The Bellmouth turns to face you. Allow another minute or three to break its wheels, swallow the core and divide. |

At four and eight minutes the cell doubles in size, even on a lean run. Pull the camera back at the same rate so the nucleus stays the same size on screen and steering still feels familiar.

Between growth spurts, vary the pressure every 25-35 seconds. Follow a school with a hunter coming in from the side, then a quiet patch of food. Give each newcomer room to show what it does and keep an escape route two bodies wide.

## 03 / What’s in the water

Let a Whisker steal your food. Give it a few seconds to gather every scrap in reach, then swallow the thief and the whole pile in a single turn.

| Creature | What to watch for | Trait |
| --- | --- | --- |
| Rod swarm | Rods trail you in loose packs. Double back to catch them together. After the first growth spurt, each rod you touch feeds you one biomass. | None |
| Hook virus | A hook clings for four seconds, then takes one health point and drops off. Swallow a creature to shed all hooks. A dart or loop clears a loose virus without yielding food. | None |
| Lancer | Its body stiffens and flashes. Once it commits, it can’t turn. Lead it into a moss stem to knock off its armor and stun it long enough for a bite. | Flagellum |
| Thorn wheel | The wheel cuts across your escape route. Watch it turn at the end of a pass. Its spines fold flat for two seconds. | Barbs |
| Whisker | Fine hairs draw loose food toward the grazer. Watch the drifting motes if you lose sight of it in a crowd. | Cilia |
| Ink sac | The sac swells just before it bursts. A killing shot leaves a cloud that hurts to swim through. Eating it whole keeps the water clear. | Venom |
| Shieldback | The plate stops shots from the front and shelters the school behind it. Get a shot at its back or loop twice, once to break the plate and once to eat. | Shell |
| Bud pair | Kill one and the survivor grows a replacement in three seconds. Catch both together or finish the second quickly. A pair can regrow only once. | Buds |

### Reading the shells

A broken inner ring marks soft prey. A solid rim means armor. Two darts or one Gulp crack a standard shell. After that, a single dart kills the creature, so be quick if you want its trait. Six species carry a symbol showing which organ you can grow.

Hunters go for the nearest meal. A Lancer can plow through a school on its way to you. Watch for the school to scatter. It’s often the first warning you’ll get.

## 04 / Mutations

You’re down to two health points. Eating a Shieldback puts Shell in your next hand, alongside a repair and a second rank of Cilia. That last card would’ve pulled in the three rods you just missed.

### What turns up at the next level

The first mutation costs eight biomass. The next costs twelve, then sixteen, and so on. Any extra carries over. Pause the action and deal three cards. Aim for the first choice within 20 seconds, then one every 25-40 seconds.

Each level, the first creature you eat with a usable trait gives you a sample. Its symbol appears beside the meter and guarantees a card for that organ. If you catch two at once, the closer one to your nucleus counts. Draw the remaining cards at random, or all three if you missed out on a sample.

### Organs

| Organ | Rank I | Rank II | Rank III |
| --- | --- | --- | --- |
| Flagellum | Swim one body length farther per Burst. | Burst recharges in 2.2 seconds. | Hold two charges. |
| Barbs | Hit each enemy you dash through once. | A dash cracks armor. | Spray needles at the end of a dash. |
| Cilia | Pull in nearby food. | Draw soft prey inward as the loop closes. | Reach 50% farther. |
| Venom | Darts poison the target. | When it dies, poison spreads to a neighbor. | Poison also slows the victim. |
| Shell | Block one hit every 20 seconds. | A block knocks nearby enemies back. | Block one hit every 12 seconds. |
| Buds | One bud circles you and fires every two seconds. | Grow a second bud. | Each bud fires once a second. |

There’s room on the cell for three organs, each visible as it grows. Once the slots fill up, only upgrades to those organs and basic improvements stay in the deck. Hide the symbols on creatures whose samples you can’t use.

With all three organs fully grown, you can still improve dart speed, Burst recharge or trail length. Each successive upgrade buys a little less. If you’re hurt, you can trade one of the choices for a one-point repair.

## 05 / Three ways to hunt

Each organ card names its partner. Get both to rank II and they evolve together for free. They keep their abilities and still take up two slots.

### The Harpoon

Flagellum + Barbs

Burst pins the first two soft creatures it hits to the spines on your nose. They ride there unharmed for two seconds and count toward your next Gulp. With two already on board, a loop around one stray bacterium earns you another dash.

Miss that last bacterium and you’re stranded. Shell can cover you while Burst recharges.

### The Stomach

Cilia + Venom

The fringe pulls prey into your mouth. A successful bite leaves a puddle of digestive fluid behind for two seconds. Anything that swims into it slows down and takes poison damage.

Try swimming against a current, laying one puddle just upstream of the last. The water delivers your next meal. A flagellum comes in handy when a Lancer spoils the spot.

### The Colony

Shell + Buds

When the shell takes a hit, the two little cells circling you dart out to intercept threats. You have four seconds to slip through the crowd before they return to orbit.

Cilia pick up the food the buds leave behind. Keep some room to turn while the shell recharges.

### A run without a pairing

Barbs, Cilia and Buds work well together on paper. Dash through a Shieldback’s plate, pull its escorts into a tight loop and let the buds cover your exit. Try this combination in playtests before making the paired evolutions any stronger.

## 06 / The Bellmouth

It takes two growth spurts to get the whole rotifer on screen. By then you’ve seen those wheels turn often enough to know which way the water’s about to go.

### The feeding cycle

A wheel winds up for 1.5 seconds. Flecks of debris bend toward a striped cone. Swim across the flow or Burst sideways. While the Bellmouth feeds, a school gathers alongside its head.

After a sweep, the wheel overheats and unfolds for four seconds. One loop around its bright hub or six dart hits will crack it. It takes two cracks to break a wheel. Damage carries over between sweeps.

The wheels take turns until one breaks. Leave a calm side to swim on and a fresh school between passes. If the fight runs past two minutes, shorten the rests but keep the full warning.

### The last bite

With both wheels gone, the shell falls away. The soft core flees in wide arcs and scatters the bacteria. Cut across a bend and close one last loop around it. If the player misses twice, let the core rest a little longer and brighten the trail preview.

The whole Bellmouth folds into your cell. Your nucleus divides and one daughter drifts into the next drop. The family album keeps the shape of each cell, the organs it grew and its largest meal. When a branch dies out, it records the cause.

Samples stay in the field guide even if you die. Each pairing’s first win unlocks a strain with four health and one organ. The Harpoon passes on Flagellum, the Stomach passes on Cilia and the Colony passes on Buds. The original cell has five health and no organs.

## 07 / Under the microscope

The jelly can brush a spike without hurting you. The bright nucleus can’t. Keep that distinction visible, especially once the cell has a tail and two buds of its own.

### Where the eye goes

Let the membrane stretch on a turn and bunch up around a mouthful. The nucleus stays the same size against the dark teal water. Keep the jelly translucent so the organs show through.

The solid trail tapers at the old end. A dotted seam previews the bite. Mark each creature inside with a small inward tick and keep hit effects behind those marks. A ring around the nucleus shows when Burst is ready.

Health, biomass, time and the saved sample sit along the top. Fade that strip when a threat passes underneath. A striped line warns of a charge, converging streaks show suction and a countdown ring marks a hook. All three cues should work with the color turned off.

### Sound and motion

A mouthful of six should make one pop, a little higher than a mouthful of two. At three or more, add the click of Burst recharging. Muffle the water before the Bellmouth sweeps in. Save the deepest sound and the longest pause for the last bite.

Let players remap controls, turn off shake, reduce motion, increase trail contrast and widen the gap they can close. Use a single squeeze of the cell for impact and keep the screen brightness steady.

## 08 / A three-minute prototype

For the first playtest, let the food trail do the teaching. Once someone swallows a pack by accident, watch whether they turn back to do it again on purpose.

### What to build first

Start with one pool, six slow rods and a circle you can steer. Draw the trail, show which rods a turn will catch and let the player swallow them. Count the catch and refill Burst at three. Try it with keys and a controller before adding the dart.

For a three-minute run, add five health, Hook viruses, Lancers and the biomass meter. Flagellum, Barbs and Shell give us one pairing to test and a defensive option. End the run with a single feeding wheel.

### Five first-time players

| Watch for | What would count | What to try if it’s missing |
| --- | --- | --- |
| First bite | Four players close a loop in 30 seconds without help. | Widen the seam or bend the food trail back on itself. |
| A deliberate turn | Three go back for a second group within the first minute. | Check whether the darts kill too much. Make the Burst refill easier to spot. |
| Taking damage | Four can explain what hit them last. | Clear the space around the warning or give it more time. |
| A change of course | Players vary loop size and direction once the Lancer appears. | Change the angle of the charge or the spacing of the schools. |

### How to count a catch

Record a point every quarter body length, including during Burst. Ignore the newest body length of trail. Use the most recent crossing that encloses at least half a square body length so a quick reversal won’t waste the trail. Preview and resolve the same loop. Count each center once, then clear the strand. A circular hitbox under the soft skin will do.

Once the short run holds up, add the remaining species and organs, both growth spurts and the full Bellmouth fight. The family album and new strains can follow. Multiplayer, a cell editor, extra ponds and permanent stat boosts can wait.
