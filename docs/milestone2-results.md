# Milestone 2 results: navigating three maps

Tested 2026-12-22 on dedicated servers (loopback), Team Deathmatch, on `mp_carentan`, `mp_brecourt` and `mp_pavlov`.

## Approach
No native code was added. Smart App Control blocked a DLL with built-in navigation, so the milestone 1 DLL stays as it is and the work moved to:

| Part | File | Job |
|---|---|---|
| Map reader | `tools/nav/` (Node.js, offline) | Reads the map's collision, finds every place a player fits, reduces it to waypoints |
| Map data | `mod/.../_codbots_nav_<map>.gsc` | Generated. Waypoints, links, cover spots, patrol points |
| Getting there | `mod/.../_codbots_nav.gsc` | Route search, walking, recovery, cover |
| Where to go | `mod/.../_codbots.gsc` | Patrols between points of interest, stops to shoot enemies in sight |

| Map | Waypoints | Cover spots | Spawns connected |
|---|---|---|---|
| Carentan | 527 | 240 | 184 of 184 |
| Brecourt | 570 | 80 | 160 of 160 |
| Pavlov | 1196 | 234 | 160 of 160 |

Pictures: [Carentan](nav/mp_carentan.png), [Brecourt](nav/mp_brecourt.png), [Pavlov](nav/mp_pavlov.png).
Yellow = busy crossings, blue = other patrol points, green = cover.

## Acceptance checks
The full set ran three times on the finished code: 98 of 99 checks passed.

| Check | Result |
|---|---|
| Carentan: street to upstairs through doors, and back, from two spawns | PASS, 3 of 3 runs |
| Carentan: preferred way blocked by a player, three places | PASS, 3 of 3 |
| Brecourt: out of the trench, across open ground to a ruin, and back into the trench | PASS, 3 of 3 |
| Brecourt: trench blocked by a player, two places | PASS, 3 of 3 |
| Pavlov: street to the top floor from two spawns, back to the street, top floor to cellar | PASS, 3 of 3 |
| Pavlov: stairs and doorway blocked by a player | PASS, 3 of 3 |
| Take cover from a threat, four per map | 35 of 36. One Pavlov bot took more than 30 s |
| No teleporting | PASS, largest move in 0.1 s was about 50 units (falling down a stairwell) |
| Map without route data (`mp_harbor`) | PASS. Bots hold position and the match runs normally |

Other runs:
- **Soak:** 10 bots per map walking to random places for a minute: 92 arrivals, no failures.
- **Matches:** 4 against 4 for a minute on each map: 53 rifle kills in total, no script errors, no frame hitches after map load.
- **Milestone 1:** all 15 checks still pass.

## Known limits
- Updated in 1.1: movement is smoother and snags are fewer, see [smoother movement](smooth-movement.md).
- Bots still snag now and then and free themselves, usually within a few seconds. Pavlov's rubble is the worst.
- No prone. Ladders came with [the other maps](milestone6-maps.md). Crouch and jump links are used where a route needs them.
- Bots stop to shoot. Moving while fighting, chasing and using cover under fire are milestone 3. Cover search exists but nothing triggers it in a match yet.
- Updated in milestone 5: bots step aside for each other on stairs and in doorways, see [milestone 5](milestone5-results.md).
- Updated in milestone 4: every spawn point is now connected, and bots no longer freeze after a failed route.
- Not tested: frame time with 16 bots, and a guest on another PC.

## Adding a map
1. Extract the map's `.bsp` into `reference/bsp/`.
2. Run `node tools/nav/build.js <map> [spacing]` and look at the picture in `docs/nav/`.
3. Run `node tools/nav/foliage.js <map>` so bushes block the bots' view.
4. Add the map to the `switch` in `_codbots_nav.gsc` and in `_codbots_sight.gsc`.
5. Run `node tools/walktest.js 60 10 <map>`, and `node tools/laddertest.js <map>` if `build.js` says ladders are used.
6. Run `node tools/linktest.js <map>`, then `node tools/badlinks.js <map>` and `build.js` again: links that do not work in the game are left out.
7. If the map has bushes, run `node tools/bushedges.js <map>` and `AUTO=1 node tools/bushview.js <map>` and compare the pictures in `testenv/views_<map>/` with the verdicts. Where bots see someone a person does not, halve `level.fo_limit` for that map in `_codbots_sight.gsc`.
8. Run `node tools/nav/cases2.js <map>`, which picks route tests, then `node tools/m2test.js <map>` and `node tools/matchtest.js 1.2 5 <map>`.
9. If the map has thick fog, add where it ends to `fogEnds()` in `_codbots_sight.gsc`, and the share of roles to `_codbots_roster.gsc` if the default does not suit it.
10. If the map has Headquarters radios, run `node tools/nav/hq.js <map>` last, add the map to the `switch` in `_codbots_hq.gsc`, and run `node tools/hqtest.js <map>`.
11. If the map has bomb zones, do the same with `node tools/nav/sd.js <map>`, `_codbots_sd.gsc` and `node tools/sdtest.js <map>`.
