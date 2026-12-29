# Retrieval

Fourth step of milestone 6. Bots play Retrieval on all 16 maps. Written 2026-12-29.

**Not finished.** Since 01:09 on 2026-12-29 Smart App Control has been blocking the mod's library, after an update of the Defender definitions, although the file has not changed (see below). Without it bots cannot walk. The last corrections were therefore only tested in part, and the checks of the other modes are missing.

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
| Test | Result |
|---|---|
| Five attackers with nobody in the way (`tools/retest.js`, case p), all 16 maps | 16 of 16: everything delivered, one object after 23 to 109 seconds, two after 43 to 64 |
| Every pickup place on every map (case t) | All work. Two on Neuville did not, behind furniture that is not in the map data, and were taken out |
| The carrier dies on the way (r), the object lies somewhere on the way (f), all 16 maps | 32 of 32, with an earlier version |
| One thief, five defenders who start elsewhere (c), all 16 maps | 14 of 16 thieves stopped, with an earlier version. The other two had such a lead that nobody could get in front of them |
| Someone who is not a bot takes the object and carries it (stand-in) | Harbor, Pavlov and Ship: bots left it alone, came along, and it was delivered. On Carentan the stand-in did not get away from the object, for reasons not looked into yet. With an earlier version |
| Somebody else stands in the goal (`MOD=mod,tests/goal`, nobody has to walk for it) | Dawnville and Carentan: never delivered within 8 seconds without the correction, after 0.8 to 1.3 seconds with it |
| Full matches, five against five, five minutes, all 16 maps | 16 of 16 ended by the game, no frozen bot. 98 rounds, 45% won by the attackers. Something stolen in 42% of them, delivered in 9%. Script errors on Chateau, corrected since. All this from before the correction for the goal, so more should be delivered now |
| From round to round (`MODE=re node tools/roundtest.js`) | 18 of 18 |
| Hosted from a game window, two matches with the player on a side | All bots at work after every restart, nobody stood still, no script errors |
| Menu of `6 - Join a match` | Retrieval starts on Ship |
| Room left in the engine's table of script strings with 16 bots | 5,750 on Hurtgen, 12,500 on Carentan, as in Search and Destroy |
| Deathmatch and Team Deathmatch, all 16 maps | 32 of 32 matches ended by the game, no team kills, no frozen bot |

Still to do once the library loads again: `bash testenv/final.sh` (all parts) and `bash testenv/final.sh host`.

## The blocked library
- The file is `mod/game_mp_x86.dll`, sha256 b62986e5..., the same since 2026-12-24. Windows logs event 3077 in Microsoft-Windows-CodeIntegrity/Operational every time.
- The game then loads its own library instead and says nothing about it. Bots join under the names bot0, bot1 and so on, and do not get anywhere. `codbots_native` is 0 then, otherwise 3.
- It worked until 01:08. At 01:09 Defender got new definitions (1.469.17.0), and Windows judged the file anew.

## Found on the way
- **The goal takes notice of one player at a time.** If somebody else stands in it, the game may see only them, and the object does not count as delivered for as long as they stay. This is in the game's own script and can happen to people as well. Bots keep out of the goal now, and a bot that has been in it with the object for a second reports that itself. If you carry the object and it is not accepted, others are standing in the goal.
- **Ship's goal** is on a gangway that exists only in Retrieval, behind a rail that is only gone in Retrieval. The route data knows nothing of it, so the generator adds the way down.
- **Empty hands.** AWE can shoot the weapon out of a player's hand (`scr_awe_droponhandhit`). With only a pistol left, a bot stood still on Ship for 20 seconds with someone in view far away, and did not shoot. It uses the pistol at any distance now, and draws it at close quarters as well. Not tested yet. This concerns every mode.

## Known limits
- Most rounds are decided by shooting, as in Search and Destroy: five against five rarely last longer than a minute.
- On Depot there is only one place from where the object can be reached.
- Once in the tests two bots stood face to face on Depot for 20 seconds and did not hit each other. One of them had lost his weapon as described above. It did not happen again in more than 400 rounds, and could not be brought about on purpose. The note in the log says more now if it does.
- Behind Enemy Lines comes next. Not packaged yet.
