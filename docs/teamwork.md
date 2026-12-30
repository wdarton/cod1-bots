# Teamwork

Bots tell each other about enemies, go in loose pairs, and do what people on their team say with the game's own voice messages. In every mode except Deathmatch. Written 2026-12-30.

## Settings
| Setting | What it does |
|---|---|
| `codbots_teamwork` | 0 to 100. Blank: as the difficulty says (Greenhorn 30, Regular 65, Hardened 80, Veteran 95). 0 switches all of it off, orders included. Also as `teamwork=` in a bot's profile |
| `codbots_voice` | 1: bots say "Enemy spotted!" and answer you with the game's own voice messages. 0: they do the same in silence |

## Call-outs
- A bot that sees an enemy, or is hit by one it does not see, tells the others. Not every time, and about the same enemy at most every seven seconds.
- Teammates within 2,000 units hear it after half a second to a second. Those within 1,500 units of the place look that way. One goes there to help, sometimes two, first of all the one who keeps with the caller. Those close to the caller look for a place from where they can see the enemy as well.
- Nobody comes who is in a fight, badly hurt, a sniper, busy with the bomb or the object, or needed where they are.
- **Fair.** What is passed on is a rough place, up to a tenth or so of the distance off, and where the enemy was at that moment. If the enemy moves on, the helpers still go to the old place. After some ten seconds it is forgotten. The voice can be heard by everybody close by, so whoever has been called out can hear that too.
- "Enemy spotted!" from a person works the same way. It means the enemy closest to the middle of their screen, or else the place they are looking at.

## Loose pairs
Only in Team Deathmatch, because the other modes have their own reasons to go together. Whether a bot keeps with somebody is settled anew in every life. Two go together, or three if one would be left over. The bolder one goes first, the other one goes to a place next to the same goal by the same streets. The first one waits up to five seconds at each stop for the other to come up. While they wait they look in different directions. If they lose each other, they look for somebody closer. Snipers stay on their own.

## Orders
Press V, then 1 for commands or 2 for statements, then the number.

| Message | What bots on your team do |
|---|---|
| Follow me! (V 1 1) | Those within 1,700 units come along, one behind the other on the way you have walked. When you stop they take cover around you and look outward |
| Move in! (V 1 2) | Go to where you are looking. As an attacker in Search and Destroy or Retrieval: the attack begins for everybody |
| Fall back! (V 1 3) | Go to cover some way behind you, for nine seconds |
| Suppressing fire! (V 1 4) | Whoever can see the place you are looking at, or some of the way there, fires at it for about three seconds |
| Squad, attack left flank! / right flank! (V 1 5, V 1 6) | Go to where you are looking, in an arc to that side |
| Squad, hold this position! (V 1 7) | Take cover around the place where you stand now, and stay there |
| Squad, regroup! (V 1 8) | The whole team comes to you, stays for 15 seconds, and is free again |
| Enemy spotted!, Sniper! (V 2 1, V 2 6) | A call-out, see above |
| Need reinforcements! (V 2 7) | The closest three come to you |

- An order holds until the next one or until one of you dies. "Follow me!" also ends when you have not moved for a minute and a half.
- Bots still fight what they meet on the way, but do not go after anybody far from where you want them.
- In the modes with an objective, bots who follow an order leave their job, and somebody else takes it. Afterwards they take one up again. Whoever is planting, defusing or carrying the object finishes that first and does not hear you.

The rules are in `_codbots_team.gsc`. The game's own voice menus are used as they are, so people who join need nothing extra.

## Test results
All 16 maps unless noted. A stand-in walks, looks and gives the orders like a person (`node tools/teamtest.js`).

| Test | Result |
|---|---|
| Call-outs | Somebody came to help in 56 of 60 cases. The place passed on was 50 units off in the middle, 152 at most. A bot far away never noticed anything. With `codbots_teamwork 0` nobody calls out and nobody comes |
| Orders | 154 of 160 the first time. Five of the six misses are long or narrow ways that take more than the 40 seconds allowed, on Ship, Hurtgen, Neuville and Pavlov. In the sixth, on Railyard, two bots stood too close to the person. Repeated on those five maps: 57 of 60 |
| Follow me | Worked on all 16 maps. Bots are within 700 units for half to nine tenths of the way, and catch up when you stop |
| Orders in Search and Destroy, Retrieval, Headquarters and Behind Enemy Lines, 3 maps each | All passed. In Retrieval on Stalingrad the attackers sometimes win the round before the test is through |
| In a real game window | The person is recognised, 4 of 4 bots follow and regroup, a bot answers "Yes Sir!" |
| Loose pairs | Together (within 800 units) for 77 to 100% of the time on 13 maps. On Bocage, Brecourt and Ship it varies between 39 and 83%. Longest standstill 8.5 seconds |

**Does it make bots stronger?** Against other bots, no. With teamwork on one side only, on all maps and both ways round, that side won about half of the fights (roughly 1,505 to 1,473). Two bots do see the same enemy more often (37% of the time, without teamwork 27 to 29%), and they bump into each other less (167 times, without teamwork 230). There was no team kill. So it changes how they move and that they come when somebody calls, not who wins.

**The other modes**, all run again. Headquarters, Behind Enemy Lines, Retrieval, Team Deathmatch and Deathmatch ran before the last repair, which only concerns Search and Destroy. Search and Destroy and the hosted matches are from the finished code.

| Test | Result |
|---|---|
| Milestones 1 to 5 on Carentan, Brecourt and Pavlov, map change | 15, 35, 54, 39 and 41 checks, all passed. 3 of 3 |
| Walking tests on the 13 newer maps | All arrived |
| Matches in Deathmatch and Team Deathmatch, Headquarters, Retrieval, Behind Enemy Lines | All ended by the game, no team kills, no script errors |
| Headquarters, every radio on all 16 maps | 115 of 115 |
| Behind Enemy Lines, all 16 maps; its rules; settings and restarts | 192 of 192, 54 of 54, 9 of 9 |
| Retrieval, all 16 maps; from round to round | 79 of 80 (one thief got away), 18 of 18. In matches something was stolen in 36% of the rounds, before it was 35% |
| Search and Destroy, both zones of all 14 maps; interruptions and people; from round to round | Planted in 28 of 28, 27 times everybody got away. Defused in 56 of 56. 11 of 11, 18 of 18 |
| Search and Destroy, 20 matches | All ended by the game, no team kills, no script errors. 124 rounds, 67 won by the attackers. Bomb planted in 58, defused in 23, exploded in 1 |
| Hosted from a game window, all five modes, with restarts, and two minutes each of Team Deathmatch and Search and Destroy with the host's own settings | All bots at work, nobody stood still, no script errors |

## Found on the way
- **A gap between rocks on Hurtgen** that a bot had once been caught in for good. It happened again twice. Bots no longer take that way (`tools/nav/badlinks.json`).
- **Bots stopped planting the bomb** while this was being built. A comment in the middle of a line had switched off the rest of it, which counts the attackers who are in position. Only the last full check showed it, and it never was in `main`. `node tools/checkcomments.js` now looks for code hidden like that, and `testenv/final.sh` begins with it.
- **Following somebody** works by going where they went, not by going to where they are. With places next to the person, bots ended up on the other side of hedges and walls.

## Known limits
- The game tells the script in which direction a person looks, but not how far up or down. "Move in!" and the like mean the first thing in that direction at about eye level.
- "Follow me!" reaches bots within 1,700 units. Those farther away hear nothing, so use "Squad, regroup!" for them.
- At ladders and narrow doors several followers get in each other's way for some seconds, most of all on Ship.
- Bots do not look after a wounded partner, cover each other when reloading, or plan an attack together.
- On the third floor of Pavlov a bot that runs from the bomb sometimes slips on the broken stairs and is caught by the explosion. Side by side that happened in 9 of 64 rounds with this version and in 5 of 64 with the one before, so it is an old weakness and not a new one (`testenv/pavflee.sh`).
- In the package since [version 2.0](release-2.0.md).
