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
- **Walls protect from the explosion.** Tried in the game: of 35 bots within 540 units of the bomb but out of its sight, 33 survived; all five in its sight died. What the bomb destroys does not protect, it is gone by then.
- **Script error at the start of a map** when `codbots_balance` is set. The setting worked all the same, but with `developer 1` the server stopped. Fixed, in every mode.
- **Team swaps by AWE.** The scripts would have sent every bot back to its old side. And the game called off the round after the first swap, because nobody had a weapon for the other side yet. Bots now have one ready.
- **Start of a round.** All bots read the role settings at once, which took so long that the engine stopped the script in some test runs with extra logging. They are read once now.
- The game has a script error of its own when the bomb explodes on some maps (`_utility.gsc`, line 112). It does no harm.

## Known limits
- In the open, on Hurtgen above all, most rounds are decided by shooting before anyone gets to plant.
- Bots do not split up to hunt the last survivor, and do not fake a plant.
- Nobody has played it as a person yet; people were stand-ins in the tests.
- Retrieval and Behind Enemy Lines come next. Not packaged yet.
