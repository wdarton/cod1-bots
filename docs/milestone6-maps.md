# The other 13 maps

First step of milestone 6: Deathmatch and Team Deathmatch on all 16 maps that came with the game. Tested 2026-12-27 on dedicated servers (loopback).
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
RESULTS

## Seen by a person, seen by a bot
Checked with a real client at borderline spots on Hurtgen and Rocket (`node tools/bushview.js <map>`):
- Whoever the bots' rule called visible was visible in the picture, and whoever it called hidden was hidden, apart from two spots out of 14. In one the bot saw someone from between the branches of a fir; that is corrected. In the other a person saw someone whom the bot missed.
- In fog a person is a clear shape at 75% of the distance where fog hides everything, barely visible at 83%, and a trace at 87%. Bots stop at 80%. That is 3600 units on Rocket and 4000 on Hurtgen. If AWE's own fog is switched on, its distance counts.

## Worth knowing
- **Round feet.** The generator took the player for a box. In the game a player slips off an edge once the middle is about 10 units beyond it, and slides down ground steeper than about 45 degrees even when one corner would still find a hold. Since the generator knows this, bots no longer fall into the stairwell on Stalingrad or run against boulders on Hurtgen.
- **Starting points.** A bot begins its route at the closest waypoint, which could be behind a fence. The map data now says where that is so, and nooks have waypoints of their own.
- **Places without a way out.** Eight spawn points on Ship (crow's nests and railed-in platforms), four on Depot and one on Neuville have no route down. A bot that starts there keeps watch, and gives the place up after 45 seconds without seeing anyone. That costs it a point, like any suicide.
- **Falls.** A bot that slips off the same route four times goes somewhere else instead of trying for good.
- **The engine's table of script strings** is limited. Hurtgen, the largest map, first exceeded it. With 16 bots there is now room for about ROOM more there. `tests/strings` measures it.
- **More test servers at once.** The game writes a log line for every command of every bot and waited for each to reach the disk. With seven servers they fell behind and bots got stuck, which looked like a fault in the bots. Test runs now let the game collect lines first (`logfile 1`), and 13 servers keep time.

## Known limits
- 21 of the 72 ladders are used. The others end in crawl spaces, sideways exits or closed hatches.
- Two bots that meet on a ladder block each other for a few seconds, then one looks for another way.
- Bots stay off the loads on Depot's railway wagons, because they kept falling from them.
- AWE prints a script error of its own in Deathmatch when it marks a camper (`_awe.gsc`, line 2304). It does no harm.
- Headquarters, Search and Destroy, Retrieval and Behind Enemy Lines come next. Not packaged yet.
