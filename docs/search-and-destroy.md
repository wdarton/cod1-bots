# Search and Destroy

Third step of milestone 6. Bots play Search and Destroy on the 14 maps that offer it (not Chateau and Ship). Tested 2026-12-28 on dedicated servers (loopback).

## What bots do
| Side | Situation | Bots |
|---|---|---|
| Attackers | The round begins | Choose a zone. Three rounds out of five most go to one zone and one goes to the other, one in five they split in half, one in five they rush in without waiting |
| | At the zone | Take places around it. When most have arrived, or after 14 seconds, one goes in and plants while the others cover |
| | The one who plants falls | The next closest takes over. After heavy losses some try the other zone |
| | The bomb is planted | Watch it from around, and go in when they hear or see somebody defusing it |
| Defenders | The round begins | Half guard A, half guard B. With three or more at a zone, one stays in it |
| | A fight at one zone | All but one go there, and come back later |
| | The bomb is planted | One defuses, two of three go in with that one, the others cover |
| Both | Seconds before it explodes | Run out of its reach. Defenders give up when there is no time left to defuse |

- **Breaking off.** Whoever plants or defuses keeps looking round, and stops to fight when somebody turns up. Not in the last second, and not when there would be no time to start again.
- **People count.** If you stand at a zone, one bot fewer guards it. If you go for the other zone, the attackers follow. While you plant or defuse, no bot does.
- **Fair.** Bots use what the game tells every player: where the zones are, where a planted bomb lies, how much time is left, who has died. They know that somebody is planting or defusing only if they see it, or are close enough to hear it (400 to 1,200 units, depending on their awareness).
- **Rounds.** A bot that has died waits for the next round, as you do. It keeps its role, weapon and character from round to round.

## Team swaps and balancing
- If AWE swaps the teams after each round (`scr_awe_team_swap 1`), `codbots_axis`, `codbots_allies`, `codbots_team`, `codbots_lock` and the teams in the profiles swap as well. Two friends against eight bots stay two friends against eight bots. A new map starts with the settings as you wrote them.
- Uneven teams are evened out only in the seconds between two rounds, so nobody loses a life by it.

## How it knows the places
`node tools/nav/sd.js <map>` works out for each zone, from the map's own collision data, where to plant, where to stand to defuse a bomb anywhere in the zone, places around it, and where people on their way there come into view. It also finds what stands in the way only in this mode, such as the guns at Carentan's zones, takes the links it blocks out of the route data, and adds ways round it.

This goes into `_codbots_sd_<map>.gsc`. The numbers in it refer to the route data, so run it again after `tools/nav/build.js`. The script refuses to use it if the two do not belong together.

The rules are in `_codbots_sd.gsc`; `_codbots_goal.gsc` is what walking and fighting ask, whatever the mode. The game's own `sd.gsc` is not touched.

## Test results
RESULTS

## Found on the way
FOUND

## Known limits
LIMITS
