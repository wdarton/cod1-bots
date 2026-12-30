# Search and Destroy

Third step of milestone 6. Bots play Search and Destroy on the 14 maps that offer it (not Chateau and Ship). Tested 2026-12-28 on dedicated servers (loopback).

## What bots do
| Side | Situation | Bots |
|---|---|---|
| Attackers | The round begins | Choose a zone. In three rounds out of five they go to one zone, except that a team of five or more sends one to the other. In one out of five they split in half, in one out of five they rush in without waiting |
| | At the zone | Take places around it. When most have arrived, or after 14 seconds, one goes in and plants while the others cover |
| | The one who plants falls | The next closest takes over. After heavy losses some try the other zone |
| | The bomb is planted | Watch it from around, and go in when they hear or see somebody defusing it |
| Defenders | The round begins | Half guard A, half guard B. With three or more at a zone, one stays in it |
| | A fight at one zone | All but one go there, and come back later |
| | The bomb is planted | One defuses, two of three go in with that one, the others cover |
| Both | Seconds before it explodes | Run out of its reach, or behind a wall, each to a place of their own. Defenders give up when there is no time left to defuse |

- **Breaking off.** Whoever plants or defuses keeps looking round, and stops to fight when somebody turns up. Not in the last second, and not when there would be no time to start again.
- **People count.** If you stand at a zone, one bot fewer guards it. If you go for the other zone, the attackers follow. While you plant or defuse they leave it to you, and take over if you stop.
- **Fair.** Bots use what the game tells every player: where the zones are, where a planted bomb lies, how much time is left, who has died. They know that somebody is planting or defusing only if they see it, or are close enough to hear it (400 to 1,200 units, depending on their awareness).
- **Rounds.** A bot that has died waits for the next round, as you do. It keeps its role, weapon and character from round to round.

## Team swaps and balancing
- If AWE swaps the teams after each round (`scr_awe_team_swap 1`), `codbots_axis`, `codbots_allies`, `codbots_team`, `codbots_lock` and the teams in the profiles swap as well. Two friends against eight bots stay two friends against eight bots. A new map starts with the settings as you wrote them.
- Uneven teams are evened out only in the seconds between two rounds, so nobody loses a life by it.

## How it knows the places
`node tools/nav/sd.js <map>` works out for each zone, from the map's own collision data, where to plant, where to stand to defuse a bomb anywhere in the zone, places around it, and where people on their way there come into view. It also finds what stands in the way only in this mode, such as the guns at Carentan's zones, takes the links it blocks out of the route data, and adds ways round it.

This goes into `_codbots_sd_<map>.gsc`. The numbers in it refer to the route data, so run it again after `tools/nav/build.js`. The script refuses to use it if the two do not belong together.

What it has in common with the one for Retrieval is in `tools/nav/places.js`.

The rules are in `_codbots_sd.gsc`; `_codbots_goal.gsc` is what walking and fighting ask, whatever the mode. The game's own `sd.gsc` is not touched.

## Test results
On the finished code, 40 updates a second unless noted. `bash testenv/final.sh` runs them all.

| Test | Result |
|---|---|
| Five bots at each zone of each map with nobody in the way (`tools/sdtest.js`) | 84 of 84. Planted in 28 of 28 rounds, 38 seconds after the start (median; longest 64), and everybody got away from the explosion. Defused in 56 of 56, wherever in the zone the bomb lay, 20 seconds after it was planted (longest 38) |
| Somebody turns up during planting or defusing, or stands right next to the one who plants | 5 of 5: broke off, fought, and planted or defused after all; with no time to spare it carried on. 8 of 8 face to face: one of the two won within two seconds |
| Someone who is not a bot on the bots' side (stand-in) | 4 of 4: attackers came along to the other zone, defenders shared out the zones, and the bomb was left to that person. Once the stand-in did not get it in view, and a bot took over after 15 seconds |
| From round to round (`tools/roundtest.js`): team swaps, settings per side, roles, balancing, new map after a swap | 18 of 18 |
| Full matches, five against five, six minutes, all 14 maps (`MODES=sd node tools/matchtest.js 6 5`) | 14 of 14 ended by the game. 85 rounds, 51 won by the attackers. Bomb planted in 45, defused in 14, exploded in 2, the other 29 of those were decided by shooting. 624 kills, no team kills, no script errors of ours |
| Four matches at 20 updates a second, two with six against six on Hurtgen and Bocage | 6 of 6 ended by the game |
| Room left in the engine's table of script strings with 16 bots | 5,750 on Hurtgen, 8,250 on Bocage, 12,500 on Carentan. The same after seven or nine rounds as after one |
| Menus of `6 - Join a match` and `Play with bots.cmd` | Search and Destroy starts on the chosen map, in a game window as well. Chateau and Ship are turned down |

**The other modes on this code**

| Test | Result |
|---|---|
| Headquarters, all 16 maps | 115 of 115 radios captured and held; 16 of 16 matches ended by the game, 1,020 kills, no frozen bot |
| Deathmatch and Team Deathmatch, all 16 maps | 32 of 32 matches ended by the game, 647 kills, no team kills, no frozen bot |
| Walking, ladders, routes, cover on the 13 newer maps | 281 arrivals, none failed; ladders 73 of 73, and three on Ship that were not needed; routes and cover 153 of 154; blocked ways 24 of 24 |
| Carentan, Brecourt and Pavlov | Milestone 1 15 of 15, 2 35 of 35, 3 54 of 54, 4 39 of 39, 5 41 of 41, map change 3 of 3 |

- The one route that failed was a random cover spot on Tigertown's upper floor. In eight repeats of that map's tests, half of them with the version from before, it did not happen again.
- The combat tests of milestone 3 use random situations, and single ones fail now and then, more often when many servers run at once: 6 of 19 runs with earlier versions had one. The 54 of 54 is from a quiet computer. With 24 servers running, the finished version and the one from before both missed some.
- The Headquarters matches and the route tests on the 13 newer maps ran just before the last two small corrections, for taking the weapon out after planting and for grenades.

## Bots that stood still in a hosted match (fixed 2026-12-28)
In a match hosted from the game window every bot stood still for good from the first round on. The tests above had all run on dedicated servers, where it does not happen.

- **Cause.** Each round reads the scripts again. With `sv_pure 1`, the game's default, the game window may only read .pk3 files as soon as its own player has joined. The mod's scripts were single files, so they were no longer found, and nobody was steering the bots. `map_restart` in a hosted match did the same in the other modes, tried in Team Deathmatch. Release 1.1 has single files as well, so a hosted match there should lose its bots after `map_restart` too.
- **Fix.** The scripts now go into one archive, `zz_codbots.pk3` (`tools/pack.js`; since version 2.0 `zz_codbots_svr_.pk3`). The test servers, the files in `validate/` and the package builder all use it.
- **Guests** still need nothing extra: a client without the mod joined with downloads off, the game's default. With downloads on, it fetched the archive (665 KB) by itself and joined. Since version 2.0 nothing is downloaded, see [release 2.0](release-2.0.md).

| Test in a game window (`tools/hosttest.js`) | Result |
|---|---|
| Search and Destroy with single files, as before | Scripts gone after the first restart, 0 of 6 bots moving |
| The same with the archive, with and without the player of the window on a side | All bots moving again after every restart |
| Team Deathmatch and Headquarters, `map_restart` and a map change | All bots moving again |
| Four Axis and three Allies on Brecourt with the host's own settings and full rounds, the player on the Axis side | 3 full rounds started in a little over three minutes, all 7 bots moving in each, nobody stood still, no script errors |
| Match controls, restart and map change, two Search and Destroy matches on dedicated servers with the archive | 41 of 41, 15 of 15, 3 of 3, 2 of 2 ended |

## Found on the way
- **Walls protect from the explosion.** Tried in the game: of 35 bots within 540 units of the bomb but out of its sight, 33 survived; all five in its sight died. What the bomb destroys does not protect, it is gone by then.
- **Bots giving way** to another sometimes walked straight through the one they made room for, and both stood there for up to 24 seconds. They look for a place on their own side now. In 16 Headquarters matches the longest jam went from 24 seconds to 13. Short ones still happen: eight of five seconds or more in those matches. This concerns every mode.
- **Grenades** are no longer thrown up to another floor. They came back off the wall. Also in every mode.
- **Script error at the start of a map** when `codbots_balance` is set. The setting worked all the same, but with `developer 1` the server stopped. Fixed, in every mode.
- **Team swaps by AWE.** The scripts would have sent every bot back to its old side. And the game called off the round after the first swap, because nobody had a weapon for the other side yet. Bots now have one ready.
- **Start of a round.** All bots read the role settings at once, which took so long that the engine stopped the script in some test runs with extra logging. They are read once now.
- The game has a script error of its own when the bomb explodes on some maps (`_utility.gsc`, line 112). It does no harm.

## Known limits
- If somebody manages to plant on top of a wreck, bots may not get close enough to defuse it. It happened once in the tests, in the middle of the one at Neuville's zone A, where the test had put a player.
- Somebody caught in a corner may still not get away from the explosion in time.
- In the open, on Hurtgen above all, most rounds are decided by shooting before anyone gets to plant.
- Bots do not split up to hunt the last survivor, and do not fake a plant.
- [Retrieval](retrieval.md) and [Behind Enemy Lines](behind-enemy-lines.md) followed. In the package since [version 2.0](release-2.0.md).
