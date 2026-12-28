# Headquarters

Second step of milestone 6. Bots play Headquarters on all 16 maps. Tested 2026-12-28 on dedicated servers (loopback).

## What bots do
| Situation | Bots |
|---|---|
| The next radio is marked on the compass but not there yet | A third of the team goes into its circle, the others take places around it |
| The radio has appeared and is nobody's | Half of the team goes in, the others cover them. The first one in stops at once, because every second counts |
| It is ours | Two stay inside (one in a team of fewer than five), the others watch from places nearby and change place every so often |
| Someone is shutting ours down | Everybody goes in and looks for them |
| It is theirs | Two of three go in, the others cover them |
| The next radio is marked | They leave the old one, each after a moment of his own |

- **People count.** Someone who is in the circle already takes the place of a bot.
- **Fair.** Bots use what the game shows every player: where the radio is or will be, whose it is, and for the team that owns it the red bar while it is being shut down. Who is standing there they have to see for themselves.
- **In the circle** a bot fights from where it is. It does not run off for cover, sidestep out of it, or go after someone who has disappeared.
- **Elsewhere** it goes after someone only close to the radio. Otherwise it watches the place for a moment and then carries on to the radio.
- **Snipers** go in last and take the places farthest away. **Assault** goes in first.

## How it knows the places
`node tools/nav/hq.js <map>` works out for each radio, from the map's own collision data:
- up to eight spots inside the circle, next to something solid where there is anything,
- up to 14 places around it from where one can see the circle, with something to hide behind,
- where people on their way from each of the starting points come into view. That is what bots keep an eye on.

This goes into `_codbots_hq_<map>.gsc`. The numbers in it refer to the route data, so run it again after `tools/nav/build.js`. The script refuses to use it if the two do not belong together.

The rules are in `_codbots_hq.gsc`. The game's own `hq.gsc` is not touched.

@RESULTS@

## Found on the way
- **Radios out of reach.** One on Ship (the bridge) and two on Rocket (a hut with a low doorway, and an upper floor behind a ladder) could not be reached with the old route data. Nobody would have captured them, and the match would have stood still. The route data of both maps was made again with better rules for ladders that end under a ceiling, for low doorways, and for crates of 36 units. Ship now uses 19 of its 34 ladders instead of 11, Rocket its only one.
- **Jams in doorways.** A bot that stepped aside for another sometimes chose a waypoint right next to the other's way, and stood in it again. It now looks for a place that is really out of the way. This helps in every mode.
- **Starting points without a way out.** Three on Depot have one now: over the sill of the railway wagon.
- **Neuville's radios** are not where the map's script says. The lines there are commented out, the map file itself has others.

## Known limits
- Seven starting points on Ship and one each on Depot and Neuville still have no way down that bots know. In Headquarters a bot that starts there gives up after 12 seconds without seeing anyone and comes back with the next wave. That costs it a point.
- Bots do not throw grenades into the circle just because the radio is theirs.
- Search and Destroy, Retrieval and Behind Enemy Lines come next. Not packaged yet.
