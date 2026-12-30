# The other 13 maps

First step of milestone 6: Deathmatch and Team Deathmatch on all 16 maps that came with the game. Tested 2026-12-27 on dedicated servers (loopback).
Updated 2026-12-28 for [Headquarters](headquarters.md): new route data for Ship and Rocket, and more ways out on Depot. The figures below the table "Test results" are from before that, except where a date is given.
New: Bocage, Chateau, Dawnville, Depot, Harbor, Hurtgen, Neuville, POW Camp, Railyard, Rocket, Ship, Stalingrad, Tigertown.

## What was added
| | |
|---|---|
| Routes, cover spots, patrol points | Generated for each map, 276 to 1359 waypoints. Pictures in [`docs/nav/`](nav/) |
| Bushes and trees that block the bots' view | Generated for each map. Firs got a shape of their own, wide at the bottom and narrow at the top |
| Ladders | Bots climb up and down. Used on Bocage, Depot, POW Camp, Railyard and Ship |
| Fog | Bots do not see people whom fog hides. This matters on Rocket and Hurtgen |
| Roles | Shares of riflemen, assault, support and snipers chosen by how far one can see on the map |
| Menus | `Play with bots.cmd`, `6 - Join a match` and the example rotation list all 16 maps |

## Test results
On the finished code, all 13 maps, 40 updates a second:

| Test | Result |
|---|---|
| Ten bots per map walk to random places for 45 seconds (`tools/walktest.js`) | 266 arrivals, none failed. They were caught on something 56 times in all and freed themselves |
| Set routes: across the map, to the highest and the lowest place and back; four bots per map take cover (`tools/m2test.js`) | 154 of 154 |
| The usual way blocked by a player | 24 of 24 |
| 18 bots per map take cover | 230 of 234. Two could still be seen past the edge of their cover, one was not there within 30 seconds, one found no free place |
| Every ladder up and down (`tools/laddertest.js`) | 58 of 58. On Ship three of them were not needed, because there is a quicker way |
| Every single link of the route data, 26,637 of them (`tools/linktest.js`) | 199 failed three times running. 138 were taken out, 61 stay as a last resort where there is no other way |
| Full matches, five against five, both modes (`tools/matchtest.js`) | 26 of 26 ended by the game, 462 kills, no frozen bot, no team kills |
| Bushes: bots do not notice someone standing behind one (`tools/m3test.js bush`) | Noticed in 0 of 14 rounds, on Bocage, Dawnville, Neuville and Tigertown. On Chateau, Hurtgen, POW Camp, Railyard and Rocket the test found no suitable place for this part |
| 20 updates a second, on eight maps | Walking: 171 arrivals, 2 given up. Ladders: 58 of 58 |

Carentan, Brecourt and Pavlov on the same scripts: milestone 1 15 of 15, 2 35 of 35, 3 54 of 54, 4 39 of 39, 5 41 of 41. After that only ladders and the limit for leaves on Hurtgen changed, and milestone 2 passed again. Their map data is unchanged.

Longer matches with 12 bots on the two largest maps, Hurtgen and Bocage: 4 of 4 ended normally, 150 kills, no script errors.

## Seen by a person, seen by a bot
Checked with a real client at places where the bots' rule only just says "visible", eight per map (`node tools/bushedges.js`, then `AUTO=1 node tools/bushview.js <map>`):
- On Bocage, Neuville and Hurtgen a person saw nobody at five of the eight. Leaves and twigs are drawn well beyond their shapes there. Bots on these maps now need half as much green to lose sight of someone, and repeated pictures agree.
- On Rocket, Chateau and Dawnville, and again on Carentan and Brecourt, the rule was right as it was, except when a bot looked out from between the branches of a fir. That is corrected.
- Some doubtful spots remain on every map, a face between leaves or the edge of a bush.
- In fog a person is a clear shape at 75% of the distance where fog hides everything, barely visible at 83%, and a trace at 87%. Bots stop at 80%. That is 3600 units on Rocket and 4000 on Hurtgen. If AWE's own fog is switched on, its distance counts.

## Worth knowing
- **Round feet.** The generator took the player for a box. In the game a player slips off an edge once the middle is about 10 units beyond it, and slides down ground steeper than about 45 degrees even when one corner would still find a hold. Since the generator knows this, bots no longer fall into the stairwell on Stalingrad or run against boulders on Hurtgen.
- **Starting points.** A bot begins its route at the closest waypoint, which could be behind a fence. The map data now says where that is so, and nooks have waypoints of their own.
- **Places without a way out.** Seven spawn points on Ship (crow's nests and railed-in platforms), one on Depot and one on Neuville have no route down (2026-12-28; before that eight, four and one). A bot that starts there keeps watch, and gives the place up after 45 seconds without seeing anyone. That costs it a point, like any suicide.
- **Falls.** A bot that slips off the same route four times goes somewhere else instead of trying for good.
- **The engine's table of script strings** is limited. Hurtgen, the largest map, first exceeded it. With 16 bots there is now room for about 6,000 more there, 8,500 on Bocage and 12,700 on Carentan. `tests/strings` measures it.
- **More test servers at once.** The game writes a log line for every command of every bot and waited for each to reach the disk. With six or more servers they fell behind and bots got stuck, which looked like a fault in the bots. Test runs now let the game collect lines first (`logfile 1`), and 13 servers keep time.

## Known limits
- 38 of the 73 ladders are used (2026-12-28, before that 29). The generator used to refuse ladders that end under a ceiling. With the corrected rule Bocage and Harbor would gain one each and Depot three, but their route data has not been made again. The other unused ones end in crawl spaces, sideways exits or closed hatches.
- Two bots that meet on a ladder block each other for a few seconds, then one looks for another way.
- Bots stay off the loads on Depot's railway wagons, because they kept falling from them.
- AWE prints a script error of its own in Deathmatch when it marks a camper (`_awe.gsc`, line 2304). It does no harm.
- Headquarters followed on 2026-12-28, see [its own page](headquarters.md), and so did [Search and Destroy](search-and-destroy.md), [Retrieval](retrieval.md) and [Behind Enemy Lines](behind-enemy-lines.md). In the package since [version 2.0](release-2.0.md).
