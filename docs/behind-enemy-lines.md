# Behind Enemy Lines

Fifth and last step of milestone 6. Bots play Behind Enemy Lines on all 16 maps. Written 2026-12-29.

A few Allies are hunted by everybody else. Whoever kills one takes their place, and the victim becomes a hunter. The hunted get a point for every ten seconds alive and for every kill, and get better with time.

## What bots do
| Side | Situation | Bots |
|---|---|---|
| Hunters | Somebody is on the compass | Go for the closest one, but spread out if there are several. Some come by another way. When they get there and see nobody, they search around the place |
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
