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

## Test results
On the finished code, 40 updates a second unless noted:

| Test | Result |
|---|---|
| Six bots visit every radio of every map with nobody in the way (`tools/hqtest.js`) | 115 of 115 found, captured and held. Captured 21 seconds after appearing (median; longest 56), of which the game itself takes 10 |
| Full matches, five against five, six minutes, all 16 maps (`MODES=hq node tools/matchtest.js 6 5`) | 16 of 16 ended by the game. 48 radios captured by both sides together, 37 of them shut down again in 49 attempts, 968 kills, no frozen bot, no team kills, no script errors |
| Four matches at 20 updates a second, and six against six on Hurtgen and Bocage | 6 of 6 ended by the game, the last two at the score limit |
| Someone who is not a bot stands in the circle (`PERSON=1`) | At most one bot joins them while the radio is ours |
| `6 - Join a match` in a game window, and the menu of `Play with bots.cmd` | Headquarters starts on the chosen map |
| Deathmatch and Team Deathmatch, all 16 maps | 32 of 32 ended by the game, 651 kills. Only AWE's own script error when it marks a camper |
| Walking, ladders, routes, cover on the 13 newer maps | 261 arrivals, none failed; ladders 72 of 72, and four on Ship that were not needed because there is a quicker way; routes and cover 153 of 154; blocked ways 24 of 24 |
| Carentan, Brecourt and Pavlov | Milestone 1 15 of 15, 2 35 of 35, 3 54 of 54, 4 39 of 39, 5 41 of 41, map change 3 of 3 |
| Room left in the engine's table of script strings, Headquarters with 16 bots | 6,000 on Hurtgen, 8,500 on Bocage, more than 10,000 on Ship, Rocket and Tigertown |

The one route that failed is on Hurtgen: a rock at (-2480, -3327) on the way into a dead end holds bots up for several attempts. In 25 runs with this code the bot gave up three times. In 18 runs with the code from before Headquarters it was caught at the same rock but always got past in the end. The route data there is the same, so this may be chance, but it is not proven. There is no radio near it.

## Found on the way
- **Radios out of reach.** One on Ship (the bridge) and two on Rocket (a hut with a low doorway, and an upper floor behind a ladder) could not be reached with the old route data. Nobody would have captured them, and the match would have stood still. The route data of both maps was made again with better rules for ladders that end under a ceiling, for low doorways, and for crates of 36 units. Ship now uses 19 of its 34 ladders instead of 11, Rocket its only one.
- **Jams in doorways.** A bot that stepped aside for another sometimes chose a waypoint right next to the other's way, and stood in it again. It now looks for a place that is really out of the way. This helps in every mode.
- **Starting points without a way out.** Three on Depot have one now, over the sill of the railway wagon, and one on Ship.
- **Neuville's radios** are not where the map's script says. The lines there are commented out, the map file itself has others.

- **Smaller circles** (2026-12-29). Around one radio on Bocage the circle reaches 57 units instead of 120, around one on Tigertown 93. Bots did not know that and stood outside of it. On Bocage it took them up to 105 seconds to capture that one, or they did not manage at all. They go by the real size now: 48 seconds, of which 38 are the way there.

## Known limits
- Three starting points on Ship and one on Neuville that Headquarters uses still have no way down that bots know. A bot that starts there gives up after 12 seconds without seeing anyone and comes back with the next wave. That costs it a point.
- Bots do not throw grenades into the circle just because the radio is theirs.
- [Search and Destroy](search-and-destroy.md) followed the same day, then [Retrieval](retrieval.md) and [Behind Enemy Lines](behind-enemy-lines.md). In the package since [version 2.0](release-2.0.md).
