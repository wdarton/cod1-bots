# Smoother bot movement

Finished on 2026-12-24 and released in [CodBots 1.1](release-1.1.md). The request was: "Can we clean up the bot movement? It looks a little choppy when they are running around when compared to a human player."

The version before this work is saved whole in `testenv/mod_before/`. The DLL is unchanged (sha256 `aeea783b…`).

## What was wrong

- The view turned at a fixed 24 degrees per step, starting and stopping dead. This was by far the biggest part.
- Near corners in tight places the bot tapped the forward key on and off 10 times a second.
- Bots ran into each other and into standing players, then waited.
- Noises made the view flick back and forth every 1.5 seconds.
- Bots hopped after each spawn. The engine holds a new bot still for about a second, and the unsticking code took that for being stuck.
- On stairs most "slips" were false alarms: the bot stopped and planned a new route although it stood where it should.
- Some routes went to a waypoint and straight back over the same ground.
- Drawing is not the cause at a steady pace: in pictures 10 ms apart the game moves a bot evenly between server updates. Changes of pace are a different matter, see "Hesitation while running".

## What changed

| File | Change |
|---|---|
| `_codbots_nav.gsc` | Steering in `navStep` rewritten: `look` (view gathers and loses speed), `holdKeys`, `keysFor`, `routeAhead`, `passBy` and `beside2` (step round people), `edgeAhead` (brake before a drop the route does not take), `stopsHere` (come to rest on the goal), quick hop at a step too high to walk up |
| `_codbots_fight.gsc` | Turns smoothly when no enemy is in view, glances at noises by 45 degrees at most, looks for a lost enemy 2.5 times a second instead of 20. Aiming at a visible enemy and throwing grenades are unchanged |
| `_codbots.gsc` | Smooth look-around when standing; `cb_spawned` time; the stand-still report also says where the bot was going |
| `_codbots_nav_<map>.gsc` | Added `n(a,b)` marks for links narrower than their ends, and 607 direct links that save going there and back. Nothing was removed or changed |
| `tools/nav/build.js` | Writes both. The spacings the maps use (Carentan 20, Brecourt 34, Pavlov 26) are the defaults |

## The Pavlov climb

The route tests had dropped to 31 of 33. There were three separate causes:

1. **Running off the edge.** The new steering no longer slowed down for sharp corners, so on the top floor bots ran over the edge at full speed. With eight bots climbing, seven fell to their death and none reached the top. Bots now look at the floor ahead and brake when the route turns off.
2. **A stand-off that version 1.0 has as well.** A bot asked to make room could pick a spot beyond the other bot, get nowhere and then stand in the way for good. The other one was stuck, or fell while trying to get past. Version 1.0 fails the new test for this.
3. **Pacing in place.** A bot could walk to and fro above or below its next waypoint without counting as stuck. Found in a full match, where one bot did this for 20 seconds.

Two new cases in `tools/m2test.js` cover the last two: `blocked_by_idle` and `down_through_a_hole`.

## Measurements

Same routes, 8 bots, 35 seconds, no fighting.

| | Carentan 1.0 / 1.1 | Brecourt 1.0 / 1.1 | Pavlov 1.0 / 1.1 |
|---|---|---|---|
| View jerk, degrees | 2.25 / 0.62 | 1.83 / 0.54 | 2.42 / 0.73 |
| Time spent turning at full speed | 12.7 % / 0 | 10.4 % / 0 | 17.5 % / 0 |
| Below running speed | 10.2 % / 5.8 % | 9.3 % / 6.9 % | 19.5 % / 18.8 % |
| Forward key let go, per second | 0.79 / 0.19 | 0.46 / 0.25 | 1.71 / 0.47 |
| Snags | 17 / 8 | 18 / 2 | 41 / 22 |
| Slips | 13 / 0 | 11 / 2 | 30 / 12 |
| Path wobble, units | 0.47 / 0.48 | 0.36 / 0.41 | 0.51 / 0.59 |
| Time for the routes both finished | 255 / 255 s | 253 / 249 s | 129 / 127 s |

Snags vary from run to run: Carentan had 0 to 8 with nearly the same code, depending on who meets whom. The larger sample for Pavlov, the hardest map, is three sets of routes per version:

| Pavlov, 24 bots | 1.0 | 1.1 |
|---|---|---|
| Routes finished within 30 s | 34 of 37 | 39 of 41 |
| Snags | 77 | 24 |
| Slips | 68 | 19 |
| Below running speed | 16.2 % | 12.7 % |

In an earlier match on Brecourt, before the last changes, the bots' view unevenness was 0.75 degrees per step, against 0.64 for a real game client in the same match. That client followed scripted keys. It was not a person playing.

## Test results

See [release 1.1](release-1.1.md).

## Still rough

- Pavlov's rubble mound near (-8700, 10930) and a few broken stairs still take a bot more than one try.
- Two bots that meet head-on where only one fits need up to about 3 seconds to sort it out.
- Path wobble on Brecourt and Pavlov is slightly higher than in 1.0.

## Tools

- `tools/smoothtest.js [seconds] [bots] [map…]`: movement figures from a match. `COURSE=1` for fixed routes, `BASE=` for another copy of the mod, `TAG=` names the logs, `FIRST=` picks the server number, `HUMAN=1` adds a real client (use one map). `ARGS="+set smooth_seed 331"` picks other routes; `smooth_to` and `smooth_from` send everyone along one.
- `tools/runby.js <map> <seed> <name>`: a bot runs past a real client, saved as pictures in `testenv/runby_<name>/`. Carentan with seed 3 works well. `PLAY=1` replays the last recording, `FPS=100` for finer steps.
- `tools/m3test.js far` and `nade` repeat the long-range duels and the grenade throws. `BASE=` compares another copy of the mod.
- In `testenv/`: `three.sh` (three sets of routes on one map), `m2some.sh` (single route cases), `deaths.js` (the steps before a fall), `brakes.js` (where bots brake), `frozen.js` (bots that stand still on their way), `path.js` (a route waypoint by waypoint), `seg.js` (one bot, step by step), `near.js` (waypoints near a spot), `wiggle.js` (wobble and view jerk), `routes.js` (route times of two runs).

## Things that cost time

- Six servers recording every step at once made bots freeze and jump; three were fine. `tools/m2test.js` now runs three at a time (`tools/pool.js`).
- Headless servers started next to a game window exited.
- A game window that is killed leaves `__CoDMP` in the game folder, and the next start waits at a safe-mode question. `node tools/server.js unmark <process id>` clears it. A run of `runby.js` takes up to 110 seconds; a 60-second limit cut it off and caused this.

## Hesitation while running

The project owner played 1.1 and saw a slight stutter in the forward movement. Filmed on 2026-12-24 through a real client in 10 ms steps (`MODE=legs node tools/runby.js mp_brecourt 2 legs`): a bot runs straight with the forward key held, then with sidesteps of 150 ms, then with the key let go for 100 ms.

- The legs keep an even stride in all three. Held at a steady pace, the body moves evenly too.
- With the key let go, the server's speed dips from 218 to 115. On the other player's screen it dips to between 66 and 87 and then overshoots to about 270.
- That fits the missing date: a bot is drawn one step ahead, so every change of pace shows about twice as hard at its edges.
- In normal running a bot loses speed for a moment 0.35 times a second on Carentan, 0.17 on Brecourt and 0.39 on Pavlov (`node testenv/dips.js f1`). It brushes a wall or corner in about half the cases, otherwise it takes a step or lets go of the keys. Version 1.0 had about as many.

## DLL idea, not built

`testenv/dll_next/codbots_game.c` is an untested change that would let scripts walk a bot in any direction at any pace, and date each bot command. The engine leaves that date empty, so other players' games draw a bot about one step ahead of itself. The film above shows the gain is larger than first thought. It has not been built.

The compiler, Zig 0.13.0, is in `.tools/zig-windows-x86_64-0.13.0/`. `tools/build.sh` uses it and writes to `native/build/` only. Smart App Control judges every new build; if one is blocked, stop and say so rather than rebuilding to get past it.
