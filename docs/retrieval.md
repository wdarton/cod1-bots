# Retrieval

Fourth step of milestone 6. Bots play Retrieval on all 16 maps. RESULTS_DATE

One side has to steal an object, or two on Carentan, Chateau and Dawnville, and carry it to a goal. Whoever dies is out until the next round.

## What bots do
| Side | Situation | Bots |
|---|---|---|
| Attackers | The round begins | Go for one object. Where there are two, about one time in four they split in half. They wait until most have arrived, or 14 seconds, then one picks it up while the others cover. One time in five they rush in |
| | One of them has it | That one runs for the goal. Half of the others go along by the same way, the rest go ahead and secure the goal. With a second object left, two stay with the carrier and the others see to that one |
| | The carrier falls | The closest one picks the object up where it lies |
| Defenders | The round begins | Spread out around the object, and between two of them if there are two. With three or more, one stays right beside it |
| | It has been stolen | Each tries to be somewhere on the way before the thief can be there, or at the goal. Those who are too late follow. If nobody comes, some go and look |
| | It lies on the ground | Half of them stay right beside it, the others around, until the game puts it back after 60 seconds |

- **The carrier** fights when somebody is close, and never goes after anyone. Near the goal, and with someone far away who does not hit, the carrier keeps running and shoots on the way. Everybody makes room for the carrier.
- **People count.** If you stand by the object, the bots leave it to you for ten seconds. If you carry it, they come along and secure the goal. If you go for the other object, they follow.
- **Fair.** Everyone is told when the object is picked up, dropped or put back, and sees on the compass where it lies and where the goal is. Where it is while someone carries it only the attackers can see, so the defending bots do not know either. They go by where and when it was taken, and by the ways to the goal. With `scr_re_showcarrier 1` the compass shows the carrier to everyone, and then the bots use that as well.
- Team swaps, settings per side, roles and balancing between rounds work as in [Search and Destroy](search-and-destroy.md).

## How it knows the places
`node tools/nav/re.js <map>` works out, from the map's own collision data, where to stand to pick each object up, places in the goal, places around both, and the ways between them: it tries 40 ways as different bots would choose them, and notes where most of them come past and where to wait there. This goes into `_codbots_re_<map>.gsc`. The numbers in it refer to the route data, so run it again after `tools/nav/build.js`.

The rules are in `_codbots_re.gsc`. What `sd.js` and `re.js` have in common is in `tools/nav/places.js`. The game's own `re.gsc` is not touched.

