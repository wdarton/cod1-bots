# Retrieval

Fourth step of milestone 6. Bots play Retrieval on all 16 maps. Written 2026-12-29.

One side has to steal an object, or two on Carentan, Chateau and Dawnville, and carry it to a goal. Whoever dies is out until the next round.

## What bots do
| Side | Situation | Bots |
|---|---|---|
| Attackers | The round begins | Go for one object. Where there are two, about one time in four they split in half. They stop some 1,500 units before it, wait until most are there or nine seconds have passed, and go in together. In a third of the rounds one of them comes by another way, in three out of ten they do not wait |
| | At the object | One or two go straight for it, the others cover. Picking it up takes half a second, so a thief who is close does that before shooting at somebody far away |
| | One of them has it | That one runs for the goal. Half of the others go along by the same way, the rest go ahead and secure the goal. With a second object left, two stay with the carrier and the others see to that one |
| | The carrier falls | The closest one picks the object up where it lies |
| Defenders | The round begins | Spread out around the object, and between two of them if there are two. With three or more, one stays right beside it. With four or more, one or two may go some way towards the others |
| | It has been stolen | Each tries to be somewhere on the way before the thief can be there, or at the goal. Those who are too late follow. If nobody comes, some go and look |
| | It lies on the ground | Half of them stay right beside it, the others around, until the game puts it back after 60 seconds |

- **The carrier** fights when somebody is close, and never goes after anyone. Near the goal, and with someone far away who does not hit, the carrier keeps running and shoots on the way. Everybody makes room for the carrier, and only the carrier goes into the goal.
- **People count.** If you stand by the object, the bots leave it to you for ten seconds. If you carry it, they come along and secure the goal. If you go for the other object, they follow.
- **Fair.** Everyone is told when the object is picked up, dropped or put back, and sees on the compass where it lies and where the goal is. Where it is while someone carries it only the attackers can see, so the defending bots do not know either. They go by where and when it was taken, and by the ways to the goal. With `scr_re_showcarrier 1` the compass shows the carrier to everyone, and then the bots use that as well.
- Team swaps, settings per side, roles and balancing between rounds work as in [Search and Destroy](search-and-destroy.md).

## How it knows the places
`node tools/nav/re.js <map>` works out, from the map's own collision data, where to stand to pick each object up, places in the goal, places around both, and the ways between them: it tries 40 ways as different bots would choose them, and notes where most of them come past and where to wait there. This goes into `_codbots_re_<map>.gsc`. The numbers in it refer to the route data, so run it again after `tools/nav/build.js`.

The rules are in `_codbots_re.gsc`. What `sd.js` and `re.js` have in common is in `tools/nav/places.js`. The game's own `re.gsc` is not touched.

## Test results
On the finished code, 40 updates a second. `bash testenv/final.sh re` runs most of it.

| Test | Result |
|---|---|
| Five attackers with nobody in the way (`tools/retest.js`, case p), all 16 maps | 16 of 16 delivered everything, a single object 28 to 87 seconds after the start, two within 47 to 60 |
| The carrier dies on the way (r), the object lies somewhere on the way (f), all 16 maps | 32 of 32 |
| The carrier is held up for 20 seconds (w), somebody else stands in the goal (b), all 16 maps | 16 of 16 each. Those who go along come back to the carrier and stay |
| One thief, five defenders who start elsewhere (c), all 16 maps | 14 of 16 thieves stopped. The other two, on Depot and POW Camp, had such a lead that nobody could get in front of them. Over 48 more chases later the same day 39 were stopped |
| Defenders with nobody coming (n), all 16 maps | They stay with the objects, except for those who go some way towards the others |
| Someone who is not a bot takes the object and carries it (stand-in, g), all 16 maps | Delivered on all of them, with bots going along. On Carentan and Dawnville only after corrections to the test and to the goal |
| Every pickup place on every map (t) | All work. Two on Neuville did not, behind furniture that is not in the map data, and were taken out |
| The second object while somebody stands in the goal (`tests/goal`), 40 and 20 updates | 12 of 12, for people as well as bots. Without the correction it never counted if the carrier was in the lower slot |
| Full matches, five against five, six minutes, all 16 maps | 16 of 16 ended by the game, no script errors, no frozen bot. 125 rounds, 45% won by the attackers. Something stolen in 35% of them, delivered in 8% |
| From round to round (`MODE=re node tools/roundtest.js`) | 18 of 18 |
| Hosted from a game window (`tools/hosttest.js re`) | All bots at work again after every restart, with the player of the window on a side. A longer match with the host's own settings: nobody stood still, no script errors |
| Menu of `6 - Join a match` | Retrieval starts on Ship |
| Room left in the engine's table of script strings with 16 bots | 5,750 on Hurtgen, 12,500 on Carentan, as in Search and Destroy |

**The other modes on this code**

| Test | Result |
|---|---|
| Search and Destroy | Both zones of all 14 maps 84 of 84, interruptions and people 11 of 11, rounds 18 of 18, matches 14 of 14 ended by the game (87 rounds, 55 won by the attackers, bomb planted in 40), four more at 20 updates and two with six against six |
| Headquarters, all 16 maps | 115 of 115 radios captured and held, 16 of 16 matches ended by the game, 1,061 kills. On Rocket one bot stood still for 20 seconds while making room for another |
| Deathmatch and Team Deathmatch, all 16 maps | 32 of 32 matches ended by the game, no team kills, no frozen bot. One script error of AWE's own, when it marks a camper in Deathmatch |
| Carentan, Brecourt and Pavlov | Milestone 1 15 of 15, 2 34 of 34, 4 39 of 39, 5 41 of 41, map change 3 of 3. Milestone 3 53 of 54 twice, each time with another of its random situations missed; both were fine when repeated |
| All four modes with rounds or restarts, hosted from a game window | Bots at work again after every restart |

The walking tests on the 13 newer maps were not repeated: neither the route data nor the walking has changed.

## When Windows blocks the library
On 2026-12-29 at 01:09 Smart App Control began to block `mod/game_mp_x86.dll`, although the file had not changed since 2026-12-24 and had been accepted all along. Defender had just received new definitions (1.469.17.0), and Windows judged the file anew. By 09:47, with definitions 1.469.20.0, it was accepted again without anything having been done about it.

- **How to tell.** The game loads its own library instead and says nothing. Bots join as bot0, bot1 and so on, and do not get anywhere. `codbots_native` is 0 then, otherwise 3. Windows logs event 3077 in Microsoft-Windows-CodeIntegrity/Operational. The test tools now stop with LIBRARY NOT LOADED.
- **It can happen again,** also to people who have the package. Waiting for the next definitions helped here. A false detection can be reported to Microsoft.

## Found on the way
- **The goal takes notice of one player at a time.** If two stand in it, the game's trigger only sees the one in the higher slot. If the other one has the object, it does not count as delivered for as long as they both stay. This is in the game's own script, and it hits whoever hosts the match first of all, because they have slot 0. Bots keep out of the goal now, and whoever has been in it with the object for a second has delivered it.
- **Ship's goal** is on a gangway that exists only in Retrieval, behind a rail that is only gone in Retrieval. The route data knows nothing of it, so the generator adds the way down. It is narrow: a bot that waited beside it met the carrier on the stairs, and the two were in each other's way for the better part of a minute. Nobody waits there any more.
- **Empty hands.** AWE can shoot the weapon out of a player's hand (`scr_awe_droponhandhit`). With only a pistol left, a bot stood still on Ship for 20 seconds with someone in view far away, and did not shoot. It uses the pistol at any distance now, and draws it at close quarters as well: 13 of 13 against somebody 700 to 1,100 units away (`tests/pistol`). This concerns every mode.

## Known limits
- Most rounds are decided by shooting, as in Search and Destroy: with five against five one side is usually gone within a minute, often before anyone gets to the object. On Hurtgen, Neuville, POW Camp and Railyard nobody got to it in the 32 rounds of the last test.
- Defenders do not go looking for the last attacker. If that one does nothing, the round goes on until the time is up.
- On Depot there is only one place from where the object can be reached.
- Two bots that stood face to face on Depot for 20 seconds and did not hit each other: explained and fixed later the same day. One of them was holding on to a ladder, see [Behind Enemy Lines](behind-enemy-lines.md).
- [Behind Enemy Lines](behind-enemy-lines.md) followed. In the package since [version 2.0](release-2.0.md).
