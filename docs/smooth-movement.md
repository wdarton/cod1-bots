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
- A game window that was killed left `__CoDMP` behind, and the next start waited at a safe-mode question. Solved on 2026-12-26, see [closing the game after tests](closing-tests.md).

## Hesitation while running

The project owner played 1.1 and saw a slight stutter in the forward movement. Filmed on 2026-12-24 through a real client in 10 ms steps (`MODE=legs node tools/runby.js mp_brecourt 2 legs`): a bot runs straight with the forward key held, then with sidesteps of 150 ms, then with the key let go for 100 ms.

- The legs keep an even stride in all three. Held at a steady pace, the body moves evenly too.
- With the key let go, the server's speed dips from 218 to 115. On the other player's screen it dips to between 66 and 87 and then overshoots to about 270.
- That fits the missing date: a bot is drawn one step ahead, so every change of pace shows about twice as hard at its edges.
- In normal running a bot loses speed for a moment 0.35 times a second on Carentan, 0.17 on Brecourt and 0.39 on Pavlov (`node testenv/dips.js f1`). It brushes a wall or corner in about half the cases, otherwise it takes a step or lets go of the keys. Version 1.0 had about as many.

## Who decides what the animation looks like

The game does. We only send what a player's keyboard and mouse would: direction, pace, stance, view and buttons, 20 times a second. From that the game picks a loop out of `mp/playeranim.script`, by movement type, stance, weapon and strafing, and plays it as fast as the player moves. People get exactly the same loops.

The campaign's soldiers use another system: a set of scripts for every soldier (`reference/pak5/animscripts`: run, stop, corner, cover, pain and so on) that choose animations and blend them over 0.2 to 0.6 seconds. Multiplayer players have no such thing.

Filmed with `MODE=lean node tools/runby.js mp_brecourt 2 lean`: a sideways share of up to 60 of 127, steady or changing every 0.1 s, does not visibly change the leg loop.

So what is left to improve is the path and the turning. Measured with `testenv/human.js`, running only: the direction of travel changes about twice as suddenly for a bot (1.26 degrees from one step to the next, on Brecourt) as for a real client on the same map (0.58). That client followed scripted keys on open ground for 15 seconds, so it flatters the comparison. Most of the sudden changes come where a bot goes from one waypoint to the next in a tight place.

**Tried and dropped on 2026-12-24:** running at the farthest spot on the route that can be reached in a straight line. Routes got 4 to 5 % quicker, but turns were no gentler, bots caught on corners more often, and one died in a route test. The project owner decided not to pursue it.

## 40 updates a second

**Where the 20 comes from.** It is the game's own default, `sv_fps 20`. The engine runs every bot's command once per server frame, scripts cannot wait for less than a frame, and the server tells the players where everyone is once per frame. A client also asks for 20 updates by default (`snaps`), 30 at most. Sending bots more commands without more server frames would show nothing: nobody is told about the steps in between.

**What `sv_fps 40` does.** The server runs, moves everybody and reports 40 times a second. Counted in recordings, a client on this PC got 549 messages in the time it used to get 275. Running speed, weapons and scripts stay the same, because scripts still work in steps of 50 ms. 30 does not work well: those steps then take 33 or 66 ms in turn.

Bots still think 20 times a second. At 40 they make half of each turn at once and the rest in the frame between (`turnView`), so that the view does not move in every second update only.

| 20 / 40 updates | Carentan | Brecourt | Pavlov |
|---|---|---|---|
| Path turns per update, degrees | 3.92 / 2.05 | 2.43 / 1.38 | 4.00 / 2.28 |
| View jumps of over 10 degrees, per second | 1.14 / 0.14 | 0.95 / 0.25 | 1.92 / 0.37 |
| Unevenness of the view, degrees | 1.04 / 0.27 | 0.77 / 0.21 | 1.19 / 0.33 |

(`UPDATES=40 ARGS="+set smooth_frames 1" COURSE=1 node tools/smoothtest.js`, then `node testenv/frames.js <log>`.)

- All suites pass at both rates: milestone 1 15, milestone 2 35, milestone 3 54, milestone 4 39, milestone 5 40. The guest and host windows, 15 checks, were run at 40.
- Server load with 16 bots: 26 to 29 % of one core, against 25 to 28 %.
- A host sees all 40, and so does a guest on the same network: 601 messages in 15 seconds through this PC's network address, with 16 bots (2026-12-30, `COUNT=1 BOTS=16 node tools/plainguest.js lan`). That is 8.7 KB a second for each guest, at 20 updates it is 5.3 KB. Guests over the internet should see what they see now, because their game asks for 20. Not tested.
- **It is the default since 2026-12-26**, after the project owner compared both and liked 40 better. To go back: `codbots_updates 20`, in the console during a match or in the settings file. `0` leaves the server's own `sv_fps` alone. Other rates are refused with a message, because they do not fit the scripts. The setting is not saved by the game: without the mod the server runs at 20 again.
- `validate/6` plays at 40, `validate/13` the same match at 20. `UPDATES=20` in front of any test tool does the same.
- Bots now fire the kar98k every 1.4 s, like a real client. At 20 it was 1.6 s.
- A narrow trench exit on Brecourt or a doorway on Pavlov can still jam a whole team for up to a minute. It happened in 2 of 40 matches at 40 and in none of about as many at 20. Repeating those two maps, 22 matches at each rate, showed no difference, so it may be chance.

## New DLL (branch `new-dll`)

Built and tried on 2026-12-24. Windows let it load on this PC; the exact build and its source are in `native/accepted/` as `game_mp_x86_dated.dll` (sha256 `b62986e5…`) and `codbots_game_dated.c`. Version 1.1 and its DLL are on the branch `main`.

What the DLL does differently:
- It stamps each bot command with the frame it belongs to. Filmed again: the dip that showed as 66 to 87 now shows as 142 to 158, and the surge after it is gone.
- It takes a forward and a right number after the packed input, from -127 to 127, in place of the movement keys. Measured with `tests/pace`: directions are exact to 0.3 degrees, and the top speeds are the ones a person has (219 forward, 175 sideways, 153 back).

What the scripts do with it:
- `walk` goes exactly where the steering means to, `easing` lets go in time to slide to rest on the goal. No more tapping of keys.
- A bot that catches on a corner pushes past it at an angle.
- A bot no longer circles where a route doubles back in the open.
- It stays low until it is clear of a low gap. Standing up too early could wedge it for many seconds.
- With an older DLL the bots would not walk; `codbots_report 1` then says so.

Same routes as above, 1.1 against the new DLL:

| | Carentan | Brecourt | Pavlov |
|---|---|---|---|
| Looks like hesitating, per bot and minute | 18.6 / 7.4 | 9.6 / 5.1 | 22.9 / 11.7 |
| Snags | 8 / 2 | 2 / 3 | 22 / 15 |
| Below running speed | 5.8 % / 3.6 % | 6.9 % / 4.9 % | 18.8 % / 15.9 % |
| Path wobble, units | 0.48 / 0.40 | 0.41 / 0.33 | 0.59 / 0.51 |
| View jerk, degrees | 0.62 / 0.54 | 0.54 / 0.47 | 0.73 / 0.70 |
| Time for the routes both finished | 255 / 238 s | 261 / 249 s | 178 / 177 s |

"Looks like hesitating" counts moments when the speed another player sees drops below 130 and recovers (`testenv/hesitate.js`). For 1.1 the exaggeration is worked out from the server's figures; the film confirms the size. What is left is mostly sharp turns and steps.

### Running on the spot

The project owner played the first version of this branch and saw a run cycle that seemed to miss frames on bots standing still. The game draws the running animation evenly in 10 ms steps, so the frames are there. The legs were getting the wrong orders, in three ways:

1. **A teammate in the line of fire.** The bot chose a new side to step to 20 times a second, so its legs reversed all the time while it stayed in place. Versions 1.0 and 1.1 have this too. It now picks one side and keeps to it (`getClear`).
2. **Hovering over a waypoint.** A bot just under or beside a point it could not count as reached ran to and fro over it for seconds. After 0.35 s a small miss now counts, and after a second it looks for another way (`NAV;hover` in the log). At a goal where someone stands, next to them will do.
3. **Running in slow motion.** The game plays the running animation slower the slower a player walks. This branch let bots shuffle at a third of full speed while they turned round to set off, and creep up to their goal. They now turn first and then run, and let go and slide to a stop, as people do.

In three matches with 12 bots there were 8 seconds in which a bot's legs reversed three times or more on the spot (`testenv/jitter.js`). In 18 matches after the fix there were none. Slow-motion running fell from about 11 seconds in three matches to about 1 (`testenv/slowmo.js`).

All suites pass on this code: milestone 1 15, milestone 2 35, milestone 3 54, milestone 4 39, milestone 5 40, guest and host 15, soak walk 87 arrivals without a failure. These figures are from the run after the fix above, six matches without script errors. A bot's shots and grenades still match a real client's; it fires the kar98k every 1.6 s against 1.4 s, as before.

Server load with 16 bots is 25 to 28 % of one core, 1.0 had 24 to 27 %.

Not done: a package from this branch (`tools/release.js` is ready for it) and the install test.

The compiler, Zig 0.13.0, is in `.tools/`, which is not in git. `tools/build.sh` writes to `native/build/` only. Smart App Control judges every new build; if one is blocked, stop and say so rather than rebuilding to get past it.
