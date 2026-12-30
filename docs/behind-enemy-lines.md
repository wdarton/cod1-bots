# Behind Enemy Lines

Fifth and last step of milestone 6. Bots play Behind Enemy Lines on all 16 maps. Written 2026-12-29.

A few Allies are hunted by everybody else. Whoever kills one takes their place, and the victim becomes a hunter. The hunted get a point for every ten seconds alive and for every kill, and get better with time.

## What bots do
| Side | Situation | Bots |
|---|---|---|
| Hunters | Somebody is on the compass | Go for the closest one, but spread out if there are several. Some come by another way. When they get there and see nobody, they search around the place, and look from sides where somebody there could be seen |
| | The marker has moved | Change direction if it has moved by a good bit. From far away the rough direction is enough |
| | Snipers | Take a place from where they can overlook the marker, and wait there |
| | Nobody is on the compass | Patrol, as in Team Deathmatch |
| Hunted | Just started, or have stayed somewhere long enough | Go to a place with walls around it that cannot be seen from far away, close by on foot, away from known enemies and from the other hunted |
| | In hiding | Keep still for some 15 to 40 seconds and watch the way they came. After a fight they move on sooner, when hurt they stay longer |
| | Somebody comes into view far away while they are on their way | Keep going, unless that is where they were going |
| | Hurt, or hurt a little and facing several | Turn round and run out of sight, unless the enemy is very close |
| Both | They change sides | Stand still while the screen would be black, then start afresh with the role and weapon they had on that side before |

- **Fair.** The hunters know what the compass shows every hunter: a marker for each of the hunted, moved every six seconds, and then only half of the way to where that player is. Bots work out the same marker. Better bots look a little ahead in the direction it has moved, never to the exact place. The hunted are told nothing, and go by what they see and hear. With `scr_bel_showoncompass 0` there are no markers for bots either.
- **Keeping still helps, for you as well.** Bots take up to twice as long to notice one of the hunted who keeps still and does not shoot, most of all when crouching.
- **Someone who has just killed one of the hunted** cannot be hurt for two seconds, and still wears the hunters' uniform. Bots leave them alone.

## Settings
- The number of bots works as in the other modes. **The game decides who is on which side,** so `codbots_axis` and `codbots_allies` only count together, and balancing, `codbots_lock`, `codbots_team` and a profile's team do nothing. `codbots_problems` says so if one of them is set.
- **Adaptation** (`codbots_adapt 1`) follows the sides. A kill counts for the sides at that moment, and as soon as a person changes sides, all bots adjust to who is on the other side now.

The rules are in `_codbots_bel.gsc`. There are no files for single maps: the hiding places come from the cover spots in the route data, and how far each can be seen from is measured in the first seconds of a map. The game's own `bel.gsc` is not touched.

## Test results
Ten bots, of whom the game makes two or three the hunted, and 40 updates a second, unless it says otherwise. `bash testenv/final.sh bel` runs most of it. All on the finished code except the two rows marked *, which are from before the last small changes.

| Test | Result |
|---|---|
| Someone who is not a bot is hunted and stands still, three hunters, two places each (`tools/beltest.js`, case h), all 16 maps | Found 32 of 32 times, after 8 to 38 seconds, half of them within 25 |
| The same in the thickest bushes (b), and without markers on the compass (n), 3 maps each | Found every time; without markers they go looking |
| A hunted bot with nobody after it (e), all 16 maps | Hides and moves on to other places on all of them |
| It is hurt and somebody comes into view (e), three times on each map | Out of sight in 48 of 48 cases. In other runs up to three of 48 failed, always in open country |
| Changing sides, with 8 bots (r), all 16 maps | 150 changes, each on the right side with a weapon of that side, two to three seconds after the kill. The sides were always as large as the game wants them |
| The same with 2 and with 10 bots, without killcam, with `scr_bel_respawndelay 4`, at 20 updates * | 78 changes, all right |
| Adaptation follows the sides (a), 5 maps | 36 of 36 |
| The victim leaves the match right after dying, or is back at once (s), 3 maps | The killer takes their place all the same |
| Settings, restart, changing to this mode from Team Deathmatch and back (`tools/belhost.js`) | 9 of 9 |
| Full matches, five minutes, all 16 maps | 16 of 16 ended by the game, 1,124 kills, 1,080 changes of sides, no team kills, no script errors, no frozen bot |
| Nine minutes with 15 bots on Hurtgen, and three matches at 20 updates a second * | All ended by the game, no script errors, no frozen bot |
| How long one of the hunted lasts in these matches | 21 seconds on average, up to 108. Each takes 1.1 hunters along. When they just walked about as in Team Deathmatch it was 17 seconds and 0.9 (one-minute matches on all maps, twice) |
| Hosted from a game window, with a restart (`tools/hosttest.js bel`), and two minutes with the host's own settings | All bots at work after the restart, nobody stood still, no script errors |
| Menu of `6 - Join a match` | Mode 6 starts on Brecourt |
| Room left in the engine's table of script strings with 16 bots | 5,750 on Hurtgen, 12,500 on Carentan, as in the other modes |

**The other modes.** Three old faults were fixed along the way, see below, so everything was run again. The matches, the chase and the milestone tests are from the finished code; the other rows are from before the last fix, which only concerns what bots do in a fight.

| Test | Result |
|---|---|
| Matches in Deathmatch and Team Deathmatch, Headquarters, Search and Destroy, Retrieval | 32 of 32, 16 of 16, 14 of 14 and 16 of 16 ended by the game, no team kills, no script errors, no frozen bot |
| Headquarters, every radio on all 16 maps | 115 of 115 |
| Search and Destroy, both zones of all 14 maps; interruptions and people; from round to round | 83 of 84 (one bot did not get away from the explosion), 11 of 11, 18 of 18 |
| Retrieval, all 16 maps; from round to round | 64 of 64 apart from the chase after a thief, 18 of 18. The chase: 39 of 48 thieves stopped, with the previous version 40 of 48 |
| Carentan, Brecourt and Pavlov | Milestone 1 15 of 15, 2 34 of 34, 4 39 of 39, 5 41 of 41, map change 3 of 3. Milestone 3 53 of 54, the missed one (running from a grenade) was fine six times out of six when repeated |
| Walking tests on the 13 newer maps | All arrived, no falls, every ladder, 24 of 24 blocked ways. One cover spot on Ship missed once, fine six times out of six when repeated |

## Found on the way
- **Back too early.** In this mode the game brings back at once whoever chooses a weapon while dead. Bots did that a fifth of a second after dying. That cancelled the game's own two seconds for the killer, who stayed behind: on the hunted side by name, invulnerable, harmless, and in the hunters' uniform. Bots now wait as long as the game makes everyone wait. People can cause the same by choosing a weapon very quickly, so the script notices anyone who is stuck like that and brings them back after three and a half seconds.
- **AWE's choice of a second weapon** did not open a menu in this mode, for people either: it asks for menus by names that only the other modes have. The script adds those names.
- **Hiding places.** Most cover spots protect from two or three sides only, and many of the hunted were shot from 1,000 units and more away. Choosing places that cannot be seen from far away made the biggest difference.
- **Script errors at the very end.** The winning point can be the one for starting a life as one of the hunted. The game then ends the match in the middle of bringing that player back, and AWE logs some 60 lines because the player has no side any more. It happened in about one match in fifteen. This is in the game's own script and AWE's, and does no harm.
- **Holding on to a ladder** (every mode). Whoever walks into a ladder takes hold of it, and nobody can shoot or hit while holding on. A bot that did so just as a fight began stood there unarmed until somebody shot it. In a test with an enemy right beside it that happened 15 times out of 15 on Railyard and Depot. Bots let go now, 30 times out of 30 on five maps (`tests/foot`). This also explains two bots who once stood face to face on Depot for 20 seconds in Retrieval.
- **Blows without effect, and friends in the way** (every mode). In a round of Retrieval on Rocket two snipers stood within arm's reach and struck at each other more than 400 times without a hit, until the time was up. Two others did not shoot for a while, because a friend stood next to the enemy. What was between the two snipers is not known, and it could not be brought about again at that place. After five blows without effect a bot now shoots (22 of 23 in a test where blows do nothing, before that 0; `tests/reach`), and one that has a friend in its line of fire for more than two and a half seconds goes somewhere else.
- **The note in the log about bots that stand still** left out snipers, because they often wait. It covers them now while they have somebody in view, and no longer counts bots that are shooting.
- **Two radios with a smaller circle** in Headquarters, see [there](headquarters.md).

## Known limits
- The hunted fight alone. They keep away from each other, but do not work together.
- The hunters do not wait for each other either, so they often come one by one.
- On Ship one of the hunted may start in a crow's nest. A bot stays up there for 90 seconds without seeing anyone before it gives up, which costs it a point and its place.
- Hunters look for you by the marker only. If you change place often, they come to where you were.
- Once in the tests a bot on Hurtgen got caught in a gap between rocks and could not get out. After 40 seconds without moving a bot gives itself up and starts again. Bots keep out of that gap since [Teamwork](teamwork.md).
- In the package since [version 2.0](release-2.0.md).
