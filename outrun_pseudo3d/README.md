# OutRun Pseudo-3D — First Pass

An OutRun-style pseudo-3D arcade racer prototype for **Godot 4.7**. Art is
SVG, and every stage has its own look.
Levels are authored entirely in standalone scripts — no track data is
hard-coded into the engine.

Open the project folder in Godot and press Play. `scenes/main.tscn` is the
main scene.

## Controls

| Keyboard | Gamepad | Action |
|---|---|---|
| Up / W | A / right trigger (analog) | Accelerate |
| Down / S | X / left trigger (analog) | Brake |
| Left / A, Right / D | Left stick (analog) / d-pad | Steer |
| R | Back/Select | Restart current stage |
| N | Start | Skip to next stage (debug) |

Reach the finish line (dark stripe) before the timer runs out. Hitting
scenery or slower traffic kills your speed. Driving on the grass slows you
down hard.

## How the rendering works

This uses the **3D-projected segments** technique (the "Road Rash / Test
Drive II" method from Lou's Pseudo 3D Page, as popularized by
codeincomplete's JavaScript racer):

- The track is a list of ~200-unit-long horizontal segments, each with a
  `curve` value (x-acceleration per segment) and real world-space `y`
  altitudes for hills.
- Each frame, segments ahead of the camera are perspective-projected
  (`screen = world * depth / z`). Curves are faked by accumulating a lateral
  offset per segment (`x += dx; dx += curve`) — this produces the classic
  OutRun road-swing where the camera appears to look around bends.
- The `dx = -(base.curve * base_percent)` correction keeps the curve shape
  stable as segments scroll through the camera (codeincomplete's fix for
  segment-boundary jitter).
- Road polygons draw front-to-back with a rising clip line (`maxy`), so
  hill crests correctly occlude the road behind them. Sprites then draw
  back-to-front (painter's algorithm), bottom-clipped against each segment's
  stored clip line so trees sink behind crests.
- Fog is a per-segment color lerp toward the theme's fog color.

Everything renders immediate-mode via `CanvasItem._draw()` in
`road_renderer.gd` — ~300 segments × a few polygons per frame, which GDScript
handles comfortably at 60 fps at this scale.

## Project layout

```
project.godot
scenes/main.tscn                  # boots main.gd
scripts/
  main.gd                         # orchestrator: levels, traffic, collisions, states
  road_renderer.gd                # pseudo-3D projection + all drawing
  player_car.gd                   # arcade physics + input
  track_builder.gd                # level authoring API (segments, curves, hills, scenery)
  track_level.gd                  # base class every level extends
  sprite_catalog.gd               # sprite registry and car liveries
  scenery_scatter.gd              # seeded roadside planting
  scenery_biomes.gd               # what grows beside what, per biome
  stage_backdrop.gd               # sky, sun and skyline
  look_timeline.gd                # blends a stage from one look to another
  hud.gd                          # speed, timer, stage, messages
  levels/
    level_01_coastal.gd           # example stage (reference for the API)
    level_02_desert.gd            # second stage, different look + layout
```

## Authoring a new level

1. Create `scripts/levels/level_03_whatever.gd`. Levels are **auto-discovered
   at startup** and played in filename order — no registration needed.
2. Extend `TrackLevel`, set metadata in `_init()`, describe the road in
   `build()`:

```gdscript
extends TrackLevel

func _init() -> void:
    level_name = "STAGE 3 — ALPINE"
    time_limit = 90.0
    traffic_count = 14
    look = load("res://resources/looks/mountains.tres")

func build(b: TrackBuilder) -> void:
    var R := TrackBuilder.ROAD
    b.add_straight(R.LENGTH.SHORT)
    b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD, R.HILL.LOW)  # length, curve, hill
    b.add_s_curves()
    b.add_hill(R.LENGTH.LONG, R.HILL.HIGH)
    b.add_downhill_to_end()      # always finish with this: returns altitude to 0
    b.add_sprite(50, "sign_palm", 1.6)                      # single placed sprite
    SceneryScatter.plant(b, look, "stage_13")               # everything else
```

Notes:
- `add_road(enter, hold, leave, curve, hill)` is the fundamental piece; the
  convenience methods wrap it. Positive curve = right, negative = left.
- Hill values are altitude change in segment-length units.
- Sprite offsets are in half-road-widths: ±1.0 is the road edge, so scenery
  belongs at |offset| ≥ ~1.3.
- End every track with `add_downhill_to_end()` so the loop point (finish →
  start) doesn't pop in altitude.

## Art direction: looks, biomes and sprites

**Looks** (`resources/looks/*.tres`, class `StageLook`) hold everything visual
about a stage: sky gradient, sun, skyline strips, one-off sky features (moon,
rainbow, balloons), aurora, ground and road colours, sea, neon grid or checker
verge, how sprites are lit, and glow. Edit them in the inspector. A level picks
one in `_init()`; without that line it gets the coastal look:

```gdscript
look = load("res://resources/looks/desert.tres")
```

**Changing along the way.** A stage can blend between looks by track position.
Set `look_keyframes` at the end of `build()`; `level_12_sunset_valley.gd` goes
from dry noon to lush to sunset this way. Blended looks need the same number of
sky points and skyline strips. In split screen each driver sees the light for
where they are. Use it on tours: on a circuit it would repeat every lap.

**Biomes** (`scripts/scenery_biomes.gd`) say what grows beside what. In
`build()`, once the road is laid:

```gdscript
SceneryScatter.plant(b, look, "stage_02")
```

The last argument is the seed: the same string always gives the same scenery,
so every time-trial run is on the same track. `near_gap` controls how
punishing run-off is. Solidity belongs to the sprite, not to where it stands,
so kerbside `rows` and `verge` cover must only use non-solid sprites.

**Sprites** are SVGs in `assets/sprites/`, listed with their world size in
`SpriteCatalog.ART`. To hand-edit one, just edit the file. To regenerate the
set, run `python3 tools/art/build.py` from the repo root, and list anything you
edited by hand in `KEEP` there first or it will be overwritten. Raster scale
and mipmaps are ordinary import settings.

**Cars** are also SVG, but recoloured at runtime: the exact hex colours listed
as `SLOT_*` in `sprite_catalog.gd` are swapped for the racer's paint and for
the stage's sky. Each of the nine racers has a body of their own, set with
`car_body` on their profile; `car_texture` overrides it with finished art. All
are drawn, and collide, at the same width: the choice is a look, not an edge.
The racer select screen shows the car until a profile has a portrait or
illustration.

**Type** is Saira Black Italic (`assets/fonts/`, SIL Open Font License) with
fixed-width digits. `Settings` sets it as the default for the whole game.

**Lighting** happens in `sprite_lit.gdshader`: palette grading, edge light and
fog. Bright saturated pixels count as light sources and are left alone, which
is what keeps neon neon. `road_smooth.gdshader` anti-aliases the road and
`glow.gdshader` adds the bloom; Settings > GLOW + SMOOTHING turns both off.

Checks: `godot --headless --script res://test_visuals.gd`.

## Tuning cheat sheet

| What | Where |
|---|---|
| Top speed, accel, off-road drag, centrifugal force | constants in `player_car.gd` |
| Draw distance, fog density, FOV, camera height, road width, lane count | constants in `road_renderer.gd` |
| Segment length, stripe width, curve/hill presets | constants in `track_builder.gd` |
| Timer, traffic density | per level in `scripts/levels/*.gd` |
| Colours, sky, lighting | `resources/looks/*.tres` |

## Audio

The game is fully wired for sound but ships with **no audio files** — every
sound is a silent no-op until a matching file appears in `assets/audio/`.
The complete list of expected filenames with descriptions lives in
**`assets/audio/SOUNDS.md`**. Drop files in one at a time; nothing errors
when files are missing.

What's wired up: engine loop pitch-shifted with speed (0.7×–1.9×), off-road
rumble loop, skid on hard high-speed steering, crash (scenery) and bump
(traffic) impacts, per-second countdown beeps in the final 10 seconds,
stage-clear and game-over stings, and per-level looping music (levels name
their track via `music = "music_coastal"`; see `TrackLevel`).

Mix levels are constants at the top of `scripts/audio_manager.gd` (an
autoload registered as `Audio`).

## Settings & retro filter

SETTINGS (main menu) covers fullscreen, music/SFX volume, and the **retro
screen filter**: a custom full-resolution shader layered over everything —
luminance-preserving scanlines, chromatic color fringe, animated VHS grain
with a subtle flicker, vignette, and optional barrel distortion. Nothing is
downscaled; it's your 1080p image wearing the period costume. Every look
parameter is adjustable live from the menu (left/right to tune, applied
instantly) and persists to `user://settings.json`. The shader itself is
`assets/shaders/retro_screen.gdshader` if you want to go deeper.

## Split screen (2 & 4 players)

RACE and TIME TRIAL both ask for a player count. 2P stacks two full-width
views; 4P is quadrants. Controls: **P1** WASD + Shift boost (or gamepad 1),
**P2** Arrows + Ctrl boost (or gamepad 2), **P3/P4** gamepads 3/4 (A/RT
accelerate, X/LT brake, left stick steer, B boost). Any Start pauses; Esc
exits to the menu.

Players are real cars in each other's worlds: you appear in the other
screens in your livery color (P1 red, P2 blue, P3 green, P4 yellow), you
collide, you draft each other's slipstream, rivals dodge and bonk off all
of you, and boost canisters are first-come across everyone. Multiplayer
drops the countdown timer — it's a pure race to the line; once the first
player finishes the rest get a 20-second grace before DNF. Results boards
show everyone; best times are recorded in solo only.

Per-view draw distance scales down with player count to keep four
renderers in budget (300/200/135 segments for 1/2/4 players).

## Tuning via resources

Every gameplay tunable lives in editable `.tres` resources under
`resources/` (open them in the Godot inspector, or as text):

- `player_settings.tres` — car physics: speed, handling, air, slipstream.
- `camera_settings.tres` — view: height, FOV, draw distance, fog, and the
  camera-aim strength/delay.
- `race_settings.tres` — pack AI (cornering, dodging, rubber-banding,
  collisions) plus the **roster**: an ordered list of rival profiles.
  Roster order is grid order — the last entry starts on pole.
- `resources/rivals/*.tres` — one profile per opponent: display name,
  livery color (drives the placeholder car and the progress-bar dot),
  cruise speed as a fraction of yours, preferred racing lane, and an
  optional `car_texture` to point at real sprite art.

Missing or broken resource files fall back to identical script defaults,
so the game always boots. Adding a tenth rival = new profile + append to
the roster; levels' `rival_count` takes the first N.

## Menu, modes, and best times

The game boots to a title menu (over an idle stage backdrop) with three ways
to race: **TOUR** (point-to-point stages versus the rival pack — the
original mode), **CIRCUIT** (short looping tracks raced over 3 laps; the
turn bias makes each feel like a real ring, you can lap slower opponents,
and the finish line refills the section timer every lap — `time_limit` in a
circuit level is the per-lap allotment), and **TIME TRIAL** (tour stages,
no rivals). Plus BEST TIMES, SETTINGS, and QUIT. Each mode picks a player
count and then a stage from its own catalog: tours and circuits are
separate lists, split by the `laps` property in the level script (0 = tour,
>0 = circuit) — a new circuit is just a level file with `laps = 3`.

Finishing records a persistent per-stage top-10 in the matching mode
column (TOUR, TIME TRIAL, or CIRCUIT — circuit times are full multi-lap
totals), browsable from BEST TIMES. Race finishes show the results board;
time-trial finishes show the stage's all-time top 10 with your run
highlighted. Menus navigate with arrows / d-pad, confirm with Enter /
Space / gamepad A; Esc backs out, including from a running race.

## Driving techniques and race HUD

**Slipstream**: tuck in close behind any car at speed (within its wake, up
to ~7 segments back) and after ~half a second the tow gives +80%
acceleration and lets you overshoot top speed by 5% — then pull out and
sling past. Stay tucked too long and you'll rear-end them. This is your
deliberate passing tool against rivals who match your top speed; rivals
don't get it.

**The chase**: leading is aerodynamically expensive. Rivals draft — off
traffic, each other, and you — with the same slipstream physics you have,
and on top of it packs carry **momentum**: a speed bonus per nearby rival
(capped), so one big train or several splinter groups bridge gaps a lone
car never could. The front of the roster is genuinely faster than your
top speed — VIPER cruises at 103% — and every rival rolls per-race form
at the grid, so the same cars don't finish in the same order twice. They
burn boost out of corner exits and to close big gaps, and hungry rivals
steer for canisters instead of leaving them to you. You win in the
corners, in the draft, in traffic, and with boost timing — not on raw
pace. Traffic spawns with rhythm: loose packs, loners, and 3-abreast
rolling roadblocks. All of it is tunable in race_settings.tres.

**Boost**: every racer carries limited boost fuel (Shift / gamepad B; the
orange gauge bottom-left). It raises top speed and acceleration but grants
zero extra steering — and centrifugal force scales with your real speed, so
corners punish it twice. Burn it on straights and passes. Glowing canisters
on the track refill it, first racer through takes them (they respawn after
a while); rivals contest them and burn their own fuel per personality —
`boost_aggression` in each profile. Camera kicks on ignition.

**Progress bar**: the strip along the bottom maps the whole track —
checkpoint ticks, gold finish tick at the end, rival dots in their livery
colors, and your larger gold marker. In time trial it's just you against
the ticks.

**Shadows and air**: every car casts a soft 15%-opacity shadow on the road.
Crest a hill fast enough and the car launches — grounded motion carries the
terrain's vertical speed, so steeper + faster = bigger air (capped so jumps
stay readable). Airborne you have almost no steering, no throttle, no
centrifugal grip — and you sail clean over traffic, scenery, and grass. The
shadow stays on the road and shrinks with height; the camera absorbs most
of the jump so the road visibly drops away beneath you. Stage 6 is built
around this.

**Pause**: P or gamepad Start freezes everything mid-countdown or mid-race
(Start no longer skips stages; N remains the debug skip).

## Race structure

Races start with a 3…2…1…GO countdown — everyone gridded and held, you
last. The overall race clock (counting up, top center) starts on GO.

Checkpoint stripes divide each stage into equal sections (`checkpoint_count`
per level, default 2); the countdown timer is per-section, and crossing a
checkpoint adds the section allotment on top of whatever you had left,
OutRun style. Each crossing flashes your racing-standard
time delta against the fastest rival through that checkpoint — "+" behind
(red), "-" ahead (green), with tenths. If you're first there, it shows your
cushion over the best chaser ("-0:02.3 (LEADER)", green).

Finishing brings up the results board: finished racers with real times,
still-racing rivals below in live running order (dimmed, times filling in
as they cross — the race clock keeps running behind the board). Your row is
highlighted. Press accelerate to continue to the next stage.

## Traffic AI

NPC cars scan up to 20 segments ahead and swerve around slower cars and the
player (steering harder the closer the obstacle), then drift back toward the
road if they've wandered wide — a port of codeincomplete's `updateCarOffset`.
Cars outside the drawn window skip AI entirely.

## AI opponents

Nine named rivals (VIPER, NATASHA, BIFF, ...) race the same start-to-finish
run — Road Rash's pack model, minus the combat. You grid up last and race
through them; the HUD shows your live position bottom-right ("3rd / 10"),
nearby overtakes flash on screen, and the stage-clear message reports where
you finished.

What makes them beatable: each rival has a personality cruise speed (the
roster is a ladder from easy prey to genuinely fast), and they all brake for
curves proportionally to severity — holding your nerve through corners is
where you gain. Mild rubber-banding keeps the pack alive without feeling
rigged. They swerve around traffic, each other, and you; a failed dodge into
slow traffic costs them half their speed.

Rivals share the traffic infrastructure (same per-segment car lists), so
rendering, avoidance, and collisions need no special cases. Tuning constants
live at the top of `scripts/rivals.gd`; per-level pack size via
`rival_count` in the level script.

## Known limitations / obvious next steps

- Rivals never crash out entirely or vary behavior per lap — no rivalry
  memory, no aggression personalities beyond speed. Easy extensions in
  `rivals.gd` if the racing needs more texture. — OutRun's forks/wide freeway use a second overlapped
  road, which this architecture supports but doesn't implement.
- If you later want thousands of draw calls (dense scenery), move sprite
  drawing from `_draw()` to a `MultiMesh` or `RenderingServer` batching pass.
